#include "ActionItem.h"
#include <QQmlContext>
#include <QQmlEngine>
#include <QScopedValueRollback>

namespace md3e::message {

ActionItem::ActionItem(bool menu, QQuickItem *parent)
    : QQuickItem(parent), m_input(new ActionInput(this)), m_surface(m_input->background()),
      m_direction(new Direction(this)), m_focusTokens(new QObject(this)), m_menu(menu)
{
    setFlag(ItemIsFocusScope);
    m_input->setFocus(true);
    m_input->setObjectName(menu ? QStringLiteral("menuItemInput") : QStringLiteral("navItemInput"));
    m_surface->setObjectName(menu ? QStringLiteral("menuItemSurface") : QStringLiteral("navIndicatorHost"));
    const auto layers = m_surface->childItems();
    for (auto *layer : layers) {
        const auto name = layer->objectName();
        if (name.endsWith(QStringLiteral("Focus")))
            layer->setObjectName(menu ? QStringLiteral("menuItemFocus") : QStringLiteral("navFocusRing"));
        else if (name.endsWith(QStringLiteral("Ripple")))
            layer->setObjectName(menu ? QStringLiteral("menuItemRipple") : QStringLiteral("navRipple"));
        else if (name.endsWith(QStringLiteral("State")))
            layer->setObjectName(menu ? QStringLiteral("menuItemState") : QStringLiteral("navState"));
    }
    m_surface->setAnimateSurface(false);
    m_surface->setTokens(m_focusTokens);
    connect(m_input, &ButtonInput::hoveredChanged, this, &ActionItem::hoveredChanged);
    connect(m_input, &ButtonInput::downChanged, this, &ActionItem::downChanged);
    connect(m_input, &ButtonInput::visualFocusChanged, this, &ActionItem::visualFocusChanged);
    connect(m_input, &ButtonInput::interactionSourceChanged, this, &ActionItem::interactionSourceChanged);
    connect(m_input, &ButtonInput::clicked, this, [this] { if (isVisible() && isEnabled()) activate(); });
    connect(this, &QQuickItem::enabledChanged, this, &ActionItem::refresh);
    connect(this, &QQuickItem::visibleChanged, this, &ActionItem::refresh);
    connect(m_direction, &Direction::changed, this, &ActionItem::refresh);
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ActionItem::refresh);
}

void ActionItem::classBegin()
{
    QQuickItem::classBegin();
    // Constructors also support engine-free use; QML assignments start a
    // fresh initialization phase and must not animate from constructor defaults.
    m_initialized = false;
}

void ActionItem::componentComplete()
{
    QQuickItem::componentComplete();
    m_direction->bind();
    attached(this, "Accessible.ignored", true);
    attached(this, "LayoutMirroring.childrenInherit", true);
    if (auto *context = qmlContext(this)) {
        QQmlEngine::setContextForObject(m_input, context);
        for (const auto *name : {"Accessible.name", "Accessible.description"})
            QQmlProperty(this, QString::fromLatin1(name), context).connectNotifySignal(this, SLOT(refresh()));
        const QQmlProperty role(m_input, QStringLiteral("Accessible.role"), context);
        if (role.isValid())
            connect(role.object(), SIGNAL(pressAction()), this, SLOT(accessiblePress()));
    }
    refresh();
}

void ActionItem::accessiblePress() { m_input->click(); }

void ActionItem::describe(QAccessible::Role role, bool selected, const QString &label, const QString &description)
{
    const bool checkable = role == QAccessible::CheckBox || role == QAccessible::RadioButton;
    QString name, detail;
    if (auto *context = qmlContext(this)) {
        name = QQmlProperty::read(this, QStringLiteral("Accessible.name"), context).toString();
        detail = QQmlProperty::read(this, QStringLiteral("Accessible.description"), context).toString();
    }
    m_name = name.isEmpty() ? label : name;
    m_input->setAccessibleRole(role);
    attached(m_input, "Accessible.name", m_name, this);
    attached(m_input, "Accessible.description", detail.isEmpty() ? description : detail, this);
    attached(m_input, "Accessible.checkable", checkable, this);
    attached(m_input, "Accessible.checked", checkable && selected, this);
    attached(m_input, "Accessible.selectable", role == QAccessible::PageTab, this);
    attached(m_input, "Accessible.selected", selected && role != QAccessible::CheckBox, this);
}

void ActionItem::geometryChange(const QRectF &now, const QRectF &old)
{
    QQuickItem::geometryChange(now, old);
    if (now.size() != old.size())
        refresh();
}

void ActionItem::refresh()
{
    if (m_busy || !isComponentComplete())
        return;
    // The visual tree can still propagate visibility while its owning
    // component is being destroyed. Its attached properties are gone then.
    if (auto *context = qmlContext(this); context && !context->isValid())
        return;
    QScopedValueRollback guard(m_busy, true);
    const qreal thickness = m_menu ? metric("menu.focusThickness") : 3;
    m_focusTokens->setProperty("focusThickness", thickness);
    m_focusTokens->setProperty("focusOffset", m_menu ? -metric("menu.focusInset") - thickness : 2);
    m_surface->setFocusIndicatorColor(m_menu ? ink("menu.focusColor") : palette()->secondary());
    arrange();
    m_input->setSize(size());
    m_initialized = true;
}
} // namespace md3e::message
