#include "SplitButtonLayout.h"

#include "../Badge/ComponentSlot.h"
#include "../SplitButtonDefaults/SplitButtonDefaults.h"

#include <QQmlContext>
#include <QQmlProperty>
#include <QScopedValueRollback>

namespace md3e {

SplitButtonLayout::SplitButtonLayout(QQuickItem *parent)
    : QQuickItem(parent), m_leading(new ComponentSlot(this)), m_trailing(new ComponentSlot(this)),
      m_spacing(SplitButtonDefaults::instance()->spacing())
{
    m_leading->setObjectName(QStringLiteral("splitLeadingSlot"));
    m_trailing->setObjectName(QStringLiteral("splitTrailingSlot"));
    for (auto *slot : {m_leading, m_trailing}) {
        connect(slot, &ComponentSlot::itemChanged, this, [this, slot] {
            if (auto *item = slot->item()) {
                connect(item, &QQuickItem::implicitWidthChanged, this, &SplitButtonLayout::updateLayout);
                connect(item, &QQuickItem::implicitHeightChanged, this, &SplitButtonLayout::updateLayout);
                connect(item, &QQuickItem::heightChanged, this, &SplitButtonLayout::updateLayout);
                QQmlProperty(item, QStringLiteral("visualFocus")).connectNotifySignal(this, SLOT(updateStacking()));
            }
            updateStacking();
            updateLayout();
        });
    }
    connect(Appearance::instance(), &Appearance::tokensChanged, this, [this] {
        if (!m_explicitSpacing)
            applySpacing(SplitButtonDefaults::instance()->spacing());
    });
}

SplitButtonLayout::~SplitButtonLayout()
{
    for (auto *slot : {m_leading, m_trailing}) {
        disconnect(slot, nullptr, this, nullptr);
        if (slot->item())
            disconnect(slot->item(), nullptr, this, nullptr);
    }
}

void SplitButtonLayout::componentComplete()
{
    QQuickItem::componentComplete();
    if (auto *context = qmlContext(this); context && context->isValid()) {
        QQmlProperty::write(this, QStringLiteral("LayoutMirroring.childrenInherit"), true, context);
        QQmlProperty(this, QStringLiteral("LayoutMirroring.enabled"), context)
            .connectNotifySignal(this, SLOT(updateMirroring()));
        updateMirroring();
    }
    m_leading->setSource(leadingButton());
    m_trailing->setSource(trailingButton());
    updateLayout();
}

void SplitButtonLayout::setLeadingButton(QQmlComponent *value)
{
    if (leadingButton() == value)
        return;
    m_leadingButton.set(this, value);
    if (isComponentComplete())
        m_leading->setSource(value);
    emit leadingButtonChanged();
}

void SplitButtonLayout::setTrailingButton(QQmlComponent *value)
{
    if (trailingButton() == value)
        return;
    m_trailingButton.set(this, value);
    if (isComponentComplete())
        m_trailing->setSource(value);
    emit trailingButtonChanged();
}

void SplitButtonLayout::setSpacing(qreal value)
{
    m_explicitSpacing = true;
    applySpacing(value);
}

void SplitButtonLayout::applySpacing(qreal value)
{
    if (value == m_spacing)
        return;
    m_spacing = value;
    updateLayout();
    emit spacingChanged();
}

void SplitButtonLayout::updateMirroring()
{
    auto *context = qmlContext(this);
    if (!context || !context->isValid())
        return;
    const bool rtl = QQmlProperty::read(this, QStringLiteral("LayoutMirroring.enabled"), context).toBool();
    if (m_mirrored != rtl) {
        m_mirrored = rtl;
        updateLayout();
    }
}

void SplitButtonLayout::updateStacking()
{
    // The focus ring extends across the seam; it must paint above its neighbor.
    for (auto *slot : {m_leading, m_trailing})
        slot->setZ(slot->item() && slot->item()->property("visualFocus").toBool() ? 1 : 0);
}

void SplitButtonLayout::updateLayout()
{
    if (m_layingOut || !isComponentComplete())
        return;
    QScopedValueRollback guard(m_layingOut, true);
    auto *lead = m_leading->item();
    auto *trail = m_trailing->item();
    const qreal leadWidth = lead ? qCeil(lead->implicitWidth()) : 0;
    const qreal trailWidth = trail ? qCeil(trail->implicitWidth()) : 0;
    const qreal gap = lead && trail ? m_spacing : 0;
    setImplicitWidth(leadWidth + gap + trailWidth);
    const qreal allocated = lead ? qMax(leadWidth, width() - trailWidth - gap) : 0;
    if (lead)
        lead->setWidth(allocated);
    if (trail)
        trail->setWidth(trailWidth);
    // A wrapping slot can change its height as a result of width allocation.
    setImplicitHeight(qMax(lead ? lead->implicitHeight() : 0, trail ? trail->implicitHeight() : 0));
    if (auto *context = qmlContext(this); context && context->isValid()) {
        QQmlProperty::write(this, QStringLiteral("Layout.minimumWidth"), implicitWidth(), context);
        QQmlProperty::write(this, QStringLiteral("Layout.minimumHeight"), implicitHeight(), context);
    }
    // Only width is allocated. A caller-supplied component keeps its height
    // (including any binding), centered in the taller of the two slots.
    const auto place = [this](ComponentSlot *slot, qreal x, qreal w) {
        const qreal h = slot->item() ? slot->item()->height() : 0;
        slot->setSize({w, h});
        slot->setPosition({x, qreal(qRound((height() - h) / 2))});
    };
    place(m_leading, m_mirrored ? width() - allocated : 0, allocated);
    place(m_trailing, m_mirrored ? 0 : allocated + gap, trailWidth);
}

void SplitButtonLayout::geometryChange(const QRectF &geometry, const QRectF &oldGeometry)
{
    QQuickItem::geometryChange(geometry, oldGeometry);
    if (geometry.size() != oldGeometry.size())
        updateLayout();
}

} // namespace md3e
