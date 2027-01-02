#include "ExtendedFabBase.h"
#include "../Badge/ComponentSlot.h"
#include "../Button/ButtonDrawing.h"
#include "../Button/ButtonRow.h"
#include "Appearance.h"
#include <QQmlContext>
#include <QQmlEngine>
#include <QQmlProperty>
#include <QScopedValueRollback>

namespace md3e {

ExtendedFabBase::ExtendedFabBase(const char *path, QQuickItem *parent)
    : QQuickItem(parent), m_input(new FabSurfaceBase(path, this, true)),
      m_iconSlot(new ComponentSlot(m_input->contentItem())), m_clip(new QQuickItem(m_input->contentItem())),
      m_textSlot(new ComponentSlot(m_clip)), m_textStyle(new ButtonRow(m_textSlot))
{
    setFlag(ItemIsFocusScope);
    m_input->setObjectName(QStringLiteral("extendedFabInput"));
    m_input->setFocus(true);
    m_clip->setClip(true);
    connect(m_input, &FabSurfaceBase::onClickChanged, this, &ExtendedFabBase::onClickChanged);
    connect(m_input, &FabSurfaceBase::shapeChanged, this, &ExtendedFabBase::shapeChanged);
    connect(m_input, &FabSurfaceBase::containerColorChanged, this, &ExtendedFabBase::containerColorChanged);
    connect(m_input, &FabSurfaceBase::contentColorChanged, this, &ExtendedFabBase::contentColorChanged);
    connect(m_input, &FabSurfaceBase::elevationChanged, this, &ExtendedFabBase::elevationChanged);
    connect(m_input, &FabSurfaceBase::interactionSourceChanged, this, &ExtendedFabBase::interactionSourceChanged);
    connect(m_input, &FabSurfaceBase::hoveredChanged, this, &ExtendedFabBase::hoveredChanged);
    connect(m_input, &FabSurfaceBase::downChanged, this, &ExtendedFabBase::downChanged);
    connect(m_input, &FabSurfaceBase::visualFocusChanged, this, &ExtendedFabBase::visualFocusChanged);
    connect(m_input, &ButtonInput::mirroredChanged, this, &ExtendedFabBase::layout);
    connect(m_input, &FabSurfaceBase::contentColorChanged, this, &ExtendedFabBase::refresh);
    connect(m_input->m_row, &ButtonRow::accessibleNameChanged, this, &ExtendedFabBase::updateName);
    connect(m_iconSlot, &ComponentSlot::itemChanged, this, [this] {
        m_input->m_row->setLeadingItem(m_iconSlot->item());
        layout();
    });
    connect(m_textSlot, &ComponentSlot::itemChanged, this, [this] {
        m_textStyle->setLeadingItem(m_textSlot->item());
        if (auto *item = m_textSlot->item())
            QQmlProperty(item, QStringLiteral("text")).connectNotifySignal(this, SLOT(updateName()));
        updateName();
        layout();
    });
    for (QQuickItem *host : {static_cast<QQuickItem *>(m_textSlot), static_cast<QQuickItem *>(m_input->m_row)}) {
        connect(host, &QQuickItem::implicitWidthChanged, this, &ExtendedFabBase::layout);
        connect(host, &QQuickItem::implicitHeightChanged, this, &ExtendedFabBase::layout);
    }
    connect(&m_spatial, &QVariantAnimation::valueChanged, this, [this](const QVariant &v) {
        m_progress = qMax(0., v.toReal());
        layout();
    });
    connect(&m_alpha, &QVariantAnimation::valueChanged, this, [this](const QVariant &v) {
        m_clip->setOpacity(v.toReal());
    });
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ExtendedFabBase::refresh);
    refresh();
}

ExtendedFabBase::~ExtendedFabBase()
{
    disconnect(m_input, nullptr, this, nullptr);
    disconnect(m_input->m_row, nullptr, this, nullptr);
    disconnect(m_iconSlot, nullptr, this, nullptr);
    disconnect(m_textSlot, nullptr, this, nullptr);
}

void ExtendedFabBase::classBegin()
{
    QQuickItem::classBegin();
    m_ready = false;
    m_input->classBegin();
}

void ExtendedFabBase::componentComplete()
{
    QQuickItem::componentComplete();
    if (auto *context = qmlContext(this); context && context->isValid()) {
        QQmlEngine::setContextForObject(m_input, context);
        QQmlProperty::write(this, QStringLiteral("Accessible.ignored"), true, context);
        QQmlProperty::write(this, QStringLiteral("LayoutMirroring.childrenInherit"), true, context);
        QQmlProperty(this, QStringLiteral("Accessible.name"), context).connectNotifySignal(this, SLOT(updateName()));
    }
    m_input->componentComplete();
    refresh();
    updateName();
    m_ready = true;
}

void ExtendedFabBase::updateName()
{
    auto *context = qmlContext(this);
    if (!context || !context->isValid())
        return;
    auto name = QQmlProperty::read(this, QStringLiteral("Accessible.name"), context).toString();
    if (name.isEmpty()) {
        auto *item = m_textSlot->item();
        name = item && item->property("lineHeightMode").isValid() ? item->property("text").toString()
                                                                  : m_input->m_row->accessibleName();
    }
    m_input->setAccessibleName(name);
}

void ExtendedFabBase::setText(QQmlComponent *value)
{
    if (m_text == value)
        return;
    m_text = value;
    if (m_ready)
        refresh();
    emit textChanged();
}

void ExtendedFabBase::setIcon(QQmlComponent *value)
{
    if (m_icon == value)
        return;
    m_icon = value;
    if (m_ready)
        refresh();
    emit iconChanged();
}

void ExtendedFabBase::setExpanded(bool value)
{
    if (m_expanded == value)
        return;
    m_expanded = value;
    updateExpansion();
    emit expandedChanged();
}

void ExtendedFabBase::updateExpansion()
{
    const bool target = !m_icon || m_expanded;
    if (!m_ready || target != m_target) {
        m_target = target;
        m_spatial.stop();
        m_alpha.stop();
        const qreal goal = target ? 1 : 0;
        if (m_ready) {
            button::animate(m_spatial, Appearance::token("animation.expressiveFastSpatial").value<QObject *>(), m_progress, goal);
            button::animate(m_alpha, Appearance::token("animation.expressiveFastEffects").value<QObject *>(), m_clip->opacity(), goal);
        } else {
            m_progress = goal;
            m_clip->setOpacity(goal);
        }
    }
    layout();
}

void ExtendedFabBase::refresh()
{
    if (!isComponentComplete())
        return;
    const auto &spec = m_input->m_token;
    m_textStyle->setMetrics(spec.value("font").value<QObject *>(), 0, 0);
    m_textStyle->setContentColor(contentColor());
    m_textSlot->setContentColor(contentColor());
    m_iconSlot->setContentColor(contentColor());
    m_iconSlot->setSource(m_icon);
    m_textSlot->setSource(m_text);
    updateExpansion();
}

void ExtendedFabBase::geometryChange(const QRectF &geometry, const QRectF &old)
{
    QQuickItem::geometryChange(geometry, old);
    if (geometry.size() != old.size())
        layout();
}

void ExtendedFabBase::layout()
{
    if (m_busy || !isComponentComplete())
        return;
    QScopedValueRollback guard(m_busy, true);
    const auto &spec = m_input->m_token;
    const auto pad = [&spec](const char *name) { return spec.value(name, spec.value("padding")).toReal(); };
    const qreal h = spec.value("height").toReal(), icon = spec.value("icon").toReal();
    const qreal minimum = spec.value("minWidth", h).toReal(), gap = spec.value("gap").toReal();
    const qreal startPad = pad("startPadding"), textPad = pad("textPadding");
    const qreal end = m_icon ? pad("endPadding") : textPad;
    const bool custom = !m_icon && !m_text;
    auto *row = m_input->m_row;
    row->setVisible(custom);
    const qreal label = custom ? row->implicitWidth() : m_textSlot->implicitWidth();
    const qreal full = qMax(minimum, (m_icon ? startPad + icon + gap : textPad) + label + end);
    const qreal progress = m_icon ? m_progress : 1;
    setImplicitSize(h + (full - h) * progress, h);
    if (auto *context = qmlContext(this); context && context->isValid()) {
        QQmlProperty::write(this, QStringLiteral("Layout.minimumWidth"), implicitWidth(), context);
        QQmlProperty::write(this, QStringLiteral("Layout.minimumHeight"), h, context);
    }
    m_input->setSize(size());
    row->setPosition({(width() - row->width()) / 2, (height() - row->height()) / 2});
    const bool rtl = m_input->mirrored();
    const qreal centered = (width() - icon) / 2;
    const qreal leading = centered + (startPad - centered) * progress;
    m_iconSlot->fit({icon, icon});
    m_iconSlot->setPosition({rtl ? width() - leading - icon : leading, (height() - icon) / 2});
    const qreal start = m_icon ? leading + icon + gap : textPad;
    const qreal room = qMax(0., width() - start - end);
    m_clip->setPosition({rtl ? end : start, 0});
    m_clip->setSize({room, height()});
    m_textSlot->setPosition({!m_icon ? (room - label) / 2 : rtl ? room - label : 0,
                             (height() - m_textSlot->height()) / 2});
}

} // namespace md3e
