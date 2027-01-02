#include "RangeSliderState.h"

namespace md3e {

void RangeSliderState::setStartValue(qreal value)
{
    updateRange(ready() ? _snap(value, trackRange().x(), m_end) : value, m_end);
}

void RangeSliderState::setEndValue(qreal value)
{
    updateRange(m_start, ready() ? _snap(value, m_start, trackRange().y()) : value);
}

void RangeSliderState::normalize()
{
    if (!ready()) {
        updateRange(m_start, m_end);
        return;
    }
    const qreal lo = _snap(qMin(m_start, m_end), trackRange().x(), trackRange().y());
    const qreal hi = _snap(qMax(m_start, m_end), lo, trackRange().y());
    updateRange(lo, hi);
}

void RangeSliderState::updateRange(qreal start, qreal end)
{
    // Commit both endpoints and their positions before notifying either thumb.
    const bool startChanged = m_start != start;
    const bool endChanged = m_end != end;
    const qreal oldStartFraction = m_startFraction;
    const qreal oldEndFraction = m_endFraction;
    m_start = start;
    m_end = end;
    m_startFraction = _fraction(start);
    m_endFraction = _fraction(end);
    if (m_startFraction != oldStartFraction)
        emit coercedStartValueAsFractionChanged();
    if (m_endFraction != oldEndFraction)
        emit coercedEndValueAsFractionChanged();
    if (startChanged) {
        emit startValueChanged();
        emit activeRangeStartChanged();
    }
    if (endChanged) {
        emit endValueChanged();
        emit activeRangeEndChanged();
    }
}

void RangeSliderState::setStartVisualFocus(bool focused)
{
    if (m_startVisualFocus == focused)
        return;
    m_startVisualFocus = focused;
    emit _startVisualFocusChanged();
}

void RangeSliderState::setEndVisualFocus(bool focused)
{
    if (m_endVisualFocus == focused)
        return;
    m_endVisualFocus = focused;
    emit _endVisualFocusChanged();
}

void RangeSliderState::setStartThumbWidth(qreal width)
{
    if (m_startThumbWidth == width)
        return;
    m_startThumbWidth = width;
    emit _startThumbWidthChanged();
}

void RangeSliderState::setEndThumbWidth(qreal width)
{
    if (m_endThumbWidth == width)
        return;
    m_endThumbWidth = width;
    emit _endThumbWidthChanged();
}

} // namespace md3e
