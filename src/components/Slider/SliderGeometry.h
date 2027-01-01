#pragma once

#include "../SliderState/SliderScale.h"
#include "Appearance.h"

namespace md3e::slider {

inline qreal metric(const char *name, int index)
{
    return Appearance::token(name).toList().value(qBound(0, index, 4)).toReal();
}

// Endpoints stay at the edges; only interior discrete values are inset.
inline qreal position(qreal length, qreal corner, bool discrete, qreal fraction)
{
    if (!discrete || fraction <= 0 || fraction >= 1 || length <= 2 * corner)
        return length * fraction;
    return corner + (length - 2 * corner) * fraction;
}

inline qreal valueAt(const SliderScale &scale, qreal position, qreal length, qreal corner)
{
    const qreal inset = scale.steps() && length > 2 * corner ? corner : 0;
    const qreal fraction = length > 0 ? (position - inset) / (length - 2 * inset) : 0;
    const auto range = scale.trackRange();
    return scale._snap(range.x() + scale.span() * fraction, range.x(), range.y());
}

inline QString formatValue(qreal value, int steps)
{
    const QString rounded = steps ? QString::number(value, 'g', 10) : QString::number(value, 'f', 1);
    return QString::number(rounded.toDouble(), 'g', QLocale::FloatingPointShortest);
}

} // namespace md3e::slider
