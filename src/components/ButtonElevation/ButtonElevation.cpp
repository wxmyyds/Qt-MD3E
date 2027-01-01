#include "ButtonElevation.h"

namespace md3e {

ButtonElevation::ButtonElevation(QObject *parent) : QObject(parent)
{
    refresh();
}

void ButtonElevation::refresh()
{
    if (m_hoveredElevation.followsTheme() && m_hoveredElevation.update(1))
        emit hoveredElevationChanged();
}

void ButtonElevation::setDefaultElevation(qreal value)
{
    if (!m_defaultElevation.assign(value))
        return;
    emit defaultElevationChanged();
}

void ButtonElevation::setPressedElevation(qreal value)
{
    if (!m_pressedElevation.assign(value))
        return;
    emit pressedElevationChanged();
}

void ButtonElevation::setFocusedElevation(qreal value)
{
    if (!m_focusedElevation.assign(value))
        return;
    emit focusedElevationChanged();
}

void ButtonElevation::setHoveredElevation(qreal value)
{
    if (!m_hoveredElevation.assign(value))
        return;
    emit hoveredElevationChanged();
}

void ButtonElevation::setDisabledElevation(qreal value)
{
    if (!m_disabledElevation.assign(value))
        return;
    emit disabledElevationChanged();
}

qreal ButtonElevation::resolve(bool enabled, bool hovered, bool focused, bool pressed) const
{
    if (!enabled) return disabledElevation();
    if (pressed) return pressedElevation();
    if (focused) return focusedElevation();
    if (hovered) return hoveredElevation();
    return defaultElevation();
}

ButtonElevation *ButtonElevation::copy(const QVariantMap &overrides) const
{
    auto *result = new ButtonElevation;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
