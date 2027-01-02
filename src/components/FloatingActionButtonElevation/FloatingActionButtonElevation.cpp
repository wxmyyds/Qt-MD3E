#include "FloatingActionButtonElevation.h"

namespace md3e {

FloatingActionButtonElevation::FloatingActionButtonElevation(QObject *parent) : QObject(parent)
{
    m_defaultElevation.update(6);
    m_pressedElevation.update(6);
    m_focusedElevation.update(6);
    m_hoveredElevation.update(8);
}

void FloatingActionButtonElevation::setDefaultElevation(qreal value)
{
    if (!m_defaultElevation.assign(value))
        return;
    emit defaultElevationChanged();
}

void FloatingActionButtonElevation::setPressedElevation(qreal value)
{
    if (!m_pressedElevation.assign(value))
        return;
    emit pressedElevationChanged();
}

void FloatingActionButtonElevation::setFocusedElevation(qreal value)
{
    if (!m_focusedElevation.assign(value))
        return;
    emit focusedElevationChanged();
}

void FloatingActionButtonElevation::setHoveredElevation(qreal value)
{
    if (!m_hoveredElevation.assign(value))
        return;
    emit hoveredElevationChanged();
}

qreal FloatingActionButtonElevation::resolve(bool hovered, bool focused, bool pressed) const
{
    if (pressed) return pressedElevation();
    if (focused) return focusedElevation();
    if (hovered) return hoveredElevation();
    return defaultElevation();
}

FloatingActionButtonElevation *FloatingActionButtonElevation::copy(const QVariantMap &overrides) const
{
    auto *result = new FloatingActionButtonElevation;
    style::copyProperties(this, result, overrides);
    return result;
}

} // namespace md3e
