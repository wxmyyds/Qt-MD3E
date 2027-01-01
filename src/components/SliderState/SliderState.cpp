#include "SliderState.h"

namespace md3e {

void SliderState::setValue(qreal value)
{
    if (ready() && m_shouldAutoSnap)
        value = _snap(value, trackRange().x(), trackRange().y());
    const bool changed = m_value != value;
    m_value = value;
    const qreal fraction = _fraction(value);
    if (m_fraction != fraction) {
        m_fraction = fraction;
        emit coercedValueAsFractionChanged();
    }
    if (changed)
        emit valueChanged();
}

void SliderState::setShouldAutoSnap(bool snap)
{
    if (m_shouldAutoSnap == snap)
        return;
    m_shouldAutoSnap = snap;
    normalize();
    emit shouldAutoSnapChanged();
}

void SliderState::setVertical(bool vertical)
{
    if (m_vertical == vertical)
        return;
    m_vertical = vertical;
    emit _verticalChanged();
}

void SliderState::setReverseVertical(bool reverse)
{
    if (m_reverseVertical == reverse)
        return;
    m_reverseVertical = reverse;
    emit _reverseVerticalChanged();
}

void SliderState::setVisualFocus(bool focused)
{
    if (m_visualFocus == focused)
        return;
    m_visualFocus = focused;
    emit _visualFocusChanged();
}

void SliderState::setThumbWidth(qreal width)
{
    if (m_thumbWidth == width)
        return;
    m_thumbWidth = width;
    emit _thumbWidthChanged();
}

void SliderState::setThumbHeight(qreal height)
{
    if (m_thumbHeight == height)
        return;
    m_thumbHeight = height;
    emit _thumbHeightChanged();
}

} // namespace md3e
