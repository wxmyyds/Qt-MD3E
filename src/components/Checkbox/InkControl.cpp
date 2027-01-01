#include "InkControl.h"
#include "../Button/ButtonStyle.h"
#include "../RippleEffect/RippleEffect.h"
#include "../StateLayer/StateLayer.h"
#include "Appearance.h"

#include <QMetaProperty>
#include <QQmlComponent>
#include <QQmlContext>
#include <QQmlEngine>
#include <QQmlInfo>
#include <QQmlProperty>
#include <QScopedValueRollback>

namespace md3e {
namespace {
constexpr std::array keys{"hovered", "focused", "pressed", "dragged"};
}

InkControl::InkControl(const QString &name, QQuickItem *parent)
    : QQuickItem(parent), m_input(new InkInput(this)), m_layer(new StateLayer), m_ripple(new RippleEffect)
{
    setFlag(ItemIsFocusScope);
    for (QQuickItem *child : std::array<QQuickItem *, 3>{m_input, m_layer, m_ripple}) {
        child->setParent(this);
        child->setParentItem(this);
    }
    m_input->setObjectName(name + QStringLiteral("Input"));
    m_input->configure(false);
    m_layer->setObjectName(name + QStringLiteral("State"));
    m_ripple->setObjectName(name + QStringLiteral("Ripple"));
    connect(m_input, &InkInput::interactionChanged, this, &InkControl::syncInteraction);
    connect(this, &QQuickItem::enabledChanged, this, &InkControl::syncInteraction);
    connect(this, &QQuickItem::visibleChanged, this, &InkControl::syncInteraction);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &InkControl::refresh);
}

InkControl::~InkControl()
{
    disconnect(m_input, nullptr, this, nullptr);
    detachSource();
}

void InkControl::geometryChange(const QRectF &geometry, const QRectF &previous)
{
    QQuickItem::geometryChange(geometry, previous);
    if (geometry.size() != previous.size()) {
        m_input->setSize(geometry.size());
        refresh();
    }
}

void InkControl::componentComplete()
{
    QQuickItem::componentComplete();
    attachSource();
    if (auto *context = qmlContext(this)) {
        QQmlProperty::write(this, QStringLiteral("LayoutMirroring.childrenInherit"), true, context);
        QQmlProperty(this, QStringLiteral("LayoutMirroring.enabled"), context)
            .connectNotifySignal(this, SLOT(updateMirroring()));
        for (const auto &key : {QStringLiteral("Accessible.name"), QStringLiteral("Accessible.description")})
            QQmlProperty(this, key, context).connectNotifySignal(this, SLOT(refresh()));
        const auto role = QQmlProperty(m_input, QStringLiteral("Accessible.role"), context);
        if (role.isValid())
            connect(role.object(), SIGNAL(pressAction()), m_input, SLOT(click()));
        updateMirroring();
    }
    syncInteraction();
}

void InkControl::updateMirroring()
{
    const bool rtl = QQmlProperty::read(this, QStringLiteral("LayoutMirroring.enabled"), qmlContext(this)).toBool();
    if (m_mirrored == rtl)
        return;
    m_mirrored = rtl;
    refresh();
    emit mirroredChanged();
}

void InkControl::setMetrics(const QSizeF &implicit, const QSizeF &minimum, bool fillWidth)
{
    setImplicitSize(implicit.width(), implicit.height());
    if (auto *context = qmlContext(this); context && isComponentComplete() && minimum != m_minimum) {
        if (minimum.width() != m_minimum.width())
            QQmlProperty::write(this, QStringLiteral("Layout.minimumWidth"), minimum.width(), context);
        if (minimum.height() != m_minimum.height())
            QQmlProperty::write(this, QStringLiteral("Layout.minimumHeight"), minimum.height(), context);
        if (fillWidth && !m_minimum.isValid())
            QQmlProperty::write(this, QStringLiteral("Layout.fillWidth"), true, context);
        m_minimum = minimum;
    }
}

void InkControl::setSemantics(QAccessible::Role role, bool checked, bool mixed, QAccessible::Role passiveRole,
                              const QString &name, const QString &description)
{
    m_input->setChecked(checked);
    auto *context = qmlContext(this);
    if (!context || !isComponentComplete())
        return;
    const bool checkable = role == QAccessible::CheckBox || role == QAccessible::RadioButton;
    QQmlProperty::write(this, QStringLiteral("Accessible.ignored"), interactive() || passiveRole == QAccessible::NoRole, context);
    if (passiveRole != QAccessible::NoRole)
        QQmlProperty::write(this, QStringLiteral("Accessible.role"), int(passiveRole), context);
    QQmlProperty::write(m_input, QStringLiteral("Accessible.ignored"), !interactive(), context);
    QQmlProperty::write(m_input, QStringLiteral("Accessible.role"), int(role), context);
    QQmlProperty::write(m_input, QStringLiteral("Accessible.checkable"), checkable, context);
    QQmlProperty::write(m_input, QStringLiteral("Accessible.checked"), checked, context);
    QQmlProperty::write(m_input, QStringLiteral("Accessible.checkStateMixed"), mixed, context);
    const auto label = QQmlProperty::read(this, QStringLiteral("Accessible.name"), context).toString();
    const auto detail = QQmlProperty::read(this, QStringLiteral("Accessible.description"), context).toString();
    QQmlProperty::write(m_input, QStringLiteral("Accessible.name"), label.isEmpty() ? name : label, context);
    QQmlProperty::write(m_input, QStringLiteral("Accessible.description"), detail.isEmpty() ? description : detail, context);
}

void InkControl::setInteractive(bool active)
{
    if (m_interactive != active) {
        detachSource();
        m_interactive = active;
        attachSource();
        m_input->configure(active);
        syncInteraction();
        emit interactiveChanged();
    }
}

void InkControl::setInteractionSource(QObject *value)
{
    if (m_source == value)
        return;
    detachSource();
    m_source = value;
    attachSource();
    syncInteraction();
    emit interactionSourceChanged();
}

void InkControl::detachSource()
{
    if (m_sourceLinks.isEmpty())
        return;
    for (const auto &link : std::as_const(m_sourceLinks))
        disconnect(link);
    m_sourceLinks.clear();
    if (m_interactive) {
        for (size_t i = 0; m_source && i < m_previous.size(); ++i) {
            if (m_previous[i].isValid())
                m_source->setProperty(keys[i], m_previous[i]);
        }
    }
}

void InkControl::attachSource()
{
    // Declarative initial bindings run before componentComplete. Capture the
    // actual host values, not the pre-binding defaults from beginCreate.
    if (!isComponentComplete() || !m_source || !m_sourceLinks.isEmpty())
        return;
    m_sourceLinks.append(connect(m_source, &QObject::destroyed, this, [this] {
        m_source = nullptr;
        m_sourceLinks.clear();
        syncInteraction();
        emit interactionSourceChanged();
    }));
    const auto *mo = m_source->metaObject();
    const auto slot = metaObject()->method(metaObject()->indexOfSlot("syncInteraction()"));
    const auto changed = metaObject()->method(metaObject()->indexOfSlot("sourceValueChanged()"));
    for (size_t i = 0; i < keys.size(); ++i) {
        const bool output = m_interactive && i < m_previous.size();
        if (output)
            m_previous[i] = m_source->property(keys[i]);
        const auto prop = mo->property(mo->indexOfProperty(keys[i]));
        if (prop.hasNotifySignal())
            m_sourceLinks.append(connect(m_source, prop.notifySignal(), this, output ? changed : slot));
    }
}

void InkControl::sourceValueChanged()
{
    if (m_publishing || !m_source || !interactive())
        return;
    // A bound host value can change while the control owns the output. Save
    // that new value for detach, but keep the live control authoritative.
    const auto *mo = m_source->metaObject();
    for (size_t i = 0; i < m_previous.size(); ++i) {
        const auto prop = mo->property(mo->indexOfProperty(keys[i]));
        if (prop.notifySignalIndex() == senderSignalIndex())
            m_previous[i] = m_source->property(keys[i]);
    }
    publish();
}

void InkControl::publish()
{
    QScopedValueRollback<bool> guard(m_publishing, true);
    // A QObject write, unlike assigning a new QML expression, preserves the
    // host's original property binding when the interaction source is released.
    for (size_t i = 0; m_source && i < m_previous.size(); ++i) {
        if (m_previous[i].isValid() && m_source->property(keys[i]).toBool() != m_interaction[i])
            m_source->setProperty(keys[i], m_interaction[i]);
    }
}

void InkControl::syncInteraction()
{
    const auto previous = m_interaction;
    const bool available = isEnabled() && isVisible();
    m_interaction = {m_input->hovered(), m_input->visualFocus(), m_input->down(), false};
    for (size_t i = 0; i < keys.size(); ++i) {
        if (!m_interactive || i == 3)
            m_interaction[i] = m_source && m_source->property(keys[i]).toBool();
        m_interaction[i] = available && m_interaction[i];
    }
    if (m_interactive && !m_sourceLinks.isEmpty())
        publish();
    m_layer->setHovered(hovered());
    m_layer->setFocused(focused());
    m_layer->setDragged(m_ripple->bounded() && dragged());
    m_ripple->setEnabled(available && (!m_ripple->bounded() || interactive()));
    refresh();
    if (!m_ripple->bounded() && pressed() != previous[2]) {
        if (pressed())
            m_ripple->startAt(m_ripple->width() / 2, m_ripple->height() / 2);
        else
            m_ripple->finish();
    }
    if (previous != m_interaction)
        emit interactionChanged();
}

void InkControl::refresh()
{
    if (m_syncing)
        return;
    // Descendants can still receive focus/visibility notifications while the
    // declarative owner is being destroyed. Its attached types are gone then.
    if (auto *context = qmlContext(this); context && !context->isValid())
        return;
    QScopedValueRollback<bool> guard(m_syncing, true);
    updateVisuals();
}

void InkControl::observe(QObject *object)
{
    if (!object)
        return;
    const auto *mo = object->metaObject();
    const auto slot = metaObject()->method(metaObject()->indexOfSlot("refresh()"));
    for (int i = QObject::staticMetaObject.propertyCount(); i < mo->propertyCount(); ++i) {
        const auto prop = mo->property(i);
        if (prop.hasNotifySignal())
            connect(object, prop.notifySignal(), this, slot, Qt::UniqueConnection);
    }
}

void InkControl::unobserve(QObject *object)
{
    if (object)
        disconnect(object, nullptr, this, SLOT(refresh()));
}

void InkControl::invoke(const QJSValue &callback, const QJSValueList &args)
{
    button::invoke(this, callback, args);
}

QQuickItem *InkControl::load(QQmlComponent *component, QQuickItem *parent)
{
    if (!component || !component->isReady())
        return nullptr;
    auto *context = component->creationContext();
    if (!context && component->engine())
        context = component->engine()->rootContext();
    if (!context || !context->isValid())
        return nullptr;
    auto *object = component->beginCreate(context);
    if (!object)
        return nullptr;
    object->setParent(parent);
    auto *item = qobject_cast<QQuickItem *>(object);
    if (item)
        item->setParentItem(parent);
    component->completeCreate();
    if (!item) {
        qmlWarning(parent) << "Content must be a visual item";
        object->deleteLater();
    }
    return item;
}

void InkControl::center(QQuickItem *item, QQuickItem *parent, qreal diameter)
{
    item->setSize({diameter, diameter});
    item->setPosition({(parent->width() - diameter) / 2, (parent->height() - diameter) / 2});
}

void InkControl::setIndicatorFeedback(QQuickItem *parent, qreal size, const QColor &color)
{
    center(m_layer, parent, size);
    center(m_ripple, parent, size);
    m_layer->setLayerRadius(size / 2);
    m_layer->setColor(color);
    m_ripple->setRadius(size / 2);
}

} // namespace md3e
