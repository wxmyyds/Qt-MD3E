#include "SliderScale.h"

#include <QQmlInfo>

#include <cmath>

namespace md3e {

void SliderScale::componentComplete()
{
    // In a declaration values can precede trackRange or arrive in reverse order.
    m_ready = true;
    normalize();
}

void SliderScale::setTrackRange(const QPointF &range)
{
    if (range.x() == m_trackRange.x() && range.y() == m_trackRange.y())
        return;
    const qreal previousSpan = span();
    m_trackRange = range;
    normalize();
    if (span() != previousSpan)
        emit _spanChanged();
    emit trackRangeChanged();
}

void SliderScale::setSteps(int steps)
{
    if (steps == m_steps)
        return;
    if (steps < 0) {
        qmlWarning(this) << "steps should be >= 0";
        return;
    }
    m_steps = steps;
    m_ticks.clear();
    normalize();
    emit tickFractionsChanged();
    emit stepsChanged();
}

const QList<qreal> &SliderScale::tickFractions() const
{
    if (m_steps > 0 && m_ticks.isEmpty()) {
        const qsizetype intervals = qsizetype(m_steps) + 1;
        m_ticks.reserve(intervals + 1);
        for (qsizetype i = 0; i <= intervals; ++i)
            m_ticks.append(qreal(i) / intervals);
    }
    return m_ticks;
}

void SliderScale::setDragging(bool dragging)
{
    if (m_dragging == dragging)
        return;
    m_dragging = dragging;
    emit isDraggingChanged();
}

void SliderScale::setRtl(bool rtl)
{
    if (m_rtl == rtl)
        return;
    m_rtl = rtl;
    emit _rtlChanged();
}

qreal SliderScale::_fraction(qreal value) const
{
    return span() > 0 ? qBound<qreal>(0, (value - m_trackRange.x()) / span(), 1) : 0;
}

qreal SliderScale::_snap(qreal value, qreal low, qreal high) const
{
    const qreal bounded = qMin(high, qMax(low, value));
    if (m_steps == 0 || span() == 0)
        return bounded;
    // A tie belongs to the lower tick. Both thumbs use the same full track grid.
    const qreal intervals = qreal(m_steps) + 1;
    const qreal tick = std::ceil((bounded - m_trackRange.x()) / span() * intervals - 0.5);
    return qMin(high, qMax(low, m_trackRange.x() + span() * (tick / intervals)));
}

qreal SliderScale::_stepDelta(bool large) const
{
    const qreal intervals = m_steps > 0 ? qreal(m_steps) + 1 : 100;
    const qreal page = qBound<qreal>(1, std::floor(intervals / 10), 10);
    return span() / intervals * (large ? page : 1);
}

} // namespace md3e
