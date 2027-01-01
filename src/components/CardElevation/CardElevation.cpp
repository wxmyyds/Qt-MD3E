#include "CardElevation.h"

namespace md3e {

CardElevation::CardElevation(QObject *parent) : QObject(parent)
{
    refresh();
}

void CardElevation::refresh()
{
    if (m_hoveredElevation.followsTheme() && m_hoveredElevation.update(1))
        emit hoveredElevationChanged();
    if (m_draggedElevation.followsTheme() && m_draggedElevation.update(6))
        emit draggedElevationChanged();
}

void CardElevation::setDefaultElevation(qreal value)
{
    if (!m_defaultElevation.assign(value))
        return;
    emit defaultElevationChanged();
}

void CardElevation::setPressedElevation(qreal value)
{
    if (!m_pressedElevation.assign(value))
        return;
    emit pressedElevationChanged();
}

void CardElevation::setFocusedElevation(qreal value)
{
    if (!m_focusedElevation.assign(value))
        return;
    emit focusedElevationChanged();
}

void CardElevation::setHoveredElevation(qreal value)
{
    if (!m_hoveredElevation.assign(value))
        return;
    emit hoveredElevationChanged();
}

void CardElevation::setDraggedElevation(qreal value)
{
    if (!m_draggedElevation.assign(value))
        return;
    emit draggedElevationChanged();
}

void CardElevation::setDisabledElevation(qreal value)
{
    if (!m_disabledElevation.assign(value))
        return;
    emit disabledElevationChanged();
}

qreal CardElevation::resolve(bool interactive, bool enabled, bool hovered, bool focused, bool pressed, bool dragged) const
{
    if (!enabled) return disabledElevation();
    if (!interactive) return defaultElevation();
    if (dragged) return draggedElevation();
    if (pressed) return pressedElevation();
    if (focused) return focusedElevation();
    if (hovered) return hoveredElevation();
    return defaultElevation();
}

CardElevation *CardElevation::copy(const QVariantMap &overrides) const
{
    auto *result = new CardElevation;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
