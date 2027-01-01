#include "SelectableChipElevation.h"

namespace md3e {

SelectableChipElevation::SelectableChipElevation(QObject *parent) : SelectableChipElevation(Variant::Input, parent) {}

SelectableChipElevation::SelectableChipElevation(Variant variant, QObject *parent) : QObject(parent), m_variant(variant)
{
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &SelectableChipElevation::refresh);
    refresh();
}

void SelectableChipElevation::refresh()
{
    const qreal base = m_variant == Variant::Elevated ? Appearance::token("chip.restingElevation").toReal() : 0;
    const qreal hover = m_variant == Variant::Input ? 0 : Appearance::token(
        m_variant == Variant::Elevated ? "chip.hoveredElevation" : "chip.restingElevation").toReal();
    if (m_elevation.followsTheme() && m_elevation.update(base))
        emit elevationChanged();
    if (m_pressedElevation.followsTheme() && m_pressedElevation.update(base))
        emit pressedElevationChanged();
    if (m_focusedElevation.followsTheme() && m_focusedElevation.update(base))
        emit focusedElevationChanged();
    if (m_hoveredElevation.followsTheme() && m_hoveredElevation.update(hover))
        emit hoveredElevationChanged();
    if (m_draggedElevation.followsTheme() && m_draggedElevation.update(Appearance::token("chip.draggedElevation").toReal()))
        emit draggedElevationChanged();
}

void SelectableChipElevation::setElevation(qreal value)
{
    if (!m_elevation.assign(value))
        return;
    emit elevationChanged();
}

void SelectableChipElevation::setPressedElevation(qreal value)
{
    if (!m_pressedElevation.assign(value))
        return;
    emit pressedElevationChanged();
}

void SelectableChipElevation::setFocusedElevation(qreal value)
{
    if (!m_focusedElevation.assign(value))
        return;
    emit focusedElevationChanged();
}

void SelectableChipElevation::setHoveredElevation(qreal value)
{
    if (!m_hoveredElevation.assign(value))
        return;
    emit hoveredElevationChanged();
}

void SelectableChipElevation::setDraggedElevation(qreal value)
{
    if (!m_draggedElevation.assign(value))
        return;
    emit draggedElevationChanged();
}

void SelectableChipElevation::setDisabledElevation(qreal value)
{
    if (!m_disabledElevation.assign(value))
        return;
    emit disabledElevationChanged();
}

qreal SelectableChipElevation::resolve(bool enabled, bool hovered, bool focused, bool pressed, bool dragged) const
{
    if (!enabled) return disabledElevation();
    if (dragged) return draggedElevation();
    if (pressed) return pressedElevation();
    if (focused) return focusedElevation();
    if (hovered) return hoveredElevation();
    return elevation();
}

SelectableChipElevation *SelectableChipElevation::copy(const QVariantMap &overrides) const
{
    auto *result = new SelectableChipElevation;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
