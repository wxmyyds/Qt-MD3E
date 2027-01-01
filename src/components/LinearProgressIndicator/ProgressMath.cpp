#include "ProgressMath.h"

#include <cmath>

namespace md3e {

qreal ProgressMath::cubicBezier(qreal x, qreal x1, qreal y1, qreal x2, qreal y2)
{
    if (x <= 0 || x >= 1)
        return qBound<qreal>(0, x, 1);
    qreal t = x;
    for (int i = 0; i < 6; ++i) {
        const qreal u = 1 - t;
        const qreal error = 3 * u * u * t * x1 + 3 * u * t * t * x2 + t * t * t - x;
        const qreal derivative = 3 * u * u * x1 + 6 * u * t * (x2 - x1) + 3 * t * t * (1 - x2);
        if (qAbs(error) < 1e-5 || qAbs(derivative) < 1e-6)
            break;
        t = qBound<qreal>(0, t - error / derivative, 1);
    }
    const qreal u = 1 - t;
    return 3 * u * u * t * y1 + 3 * u * t * t * y2 + t * t * t;
}

std::array<ProgressMath::Bar, 2> ProgressMath::linearBars(qreal cycleMs, bool drawSecond)
{
    const qreal t = std::fmod(std::fmod(cycleMs, linearDuration) + linearDuration, linearDuration);
    const auto segment = [t](qreal delay, qreal duration) {
        return emphasizedAccel((t - delay) / duration);
    };
    const Bar first{segment(250, 1000), segment(0, 1000)};
    const Bar second = drawSecond ? Bar{segment(900, 850), segment(secondHeadDelay, 850)} : Bar{};
    return {first, second};
}

ProgressMath::Arc ProgressMath::circularArc(qreal cycleMs)
{
    const qreal t = std::fmod(std::fmod(cycleMs, 6000) + 6000, 6000);
    const qreal sweep = t < 3000 ? 0.10 + 0.77 * t / 3000 : 0.87 - 0.77 * standard((t - 3000) / 3000);
    // Three continuous turns plus four emphasized quarter-turns.
    const qreal step = std::floor(t / 1500);
    const qreal extra = 90 * (step + emphasizedDecel((t - step * 1500) / 300));
    return {sweep, std::fmod(t / 6000 * 1080 + extra, 360)};
}

QVariantList ProgressMath::linearIndeterminateFractions(qreal cycleMs, bool drawSecond) const
{
    const auto bars = linearBars(cycleMs, drawSecond);
    return {bars[0].tail, bars[0].head, bars[1].tail, bars[1].head};
}

QVariantMap ProgressMath::circularIndeterminateState(qreal cycleMs) const
{
    const auto arc = circularArc(cycleMs);
    return {{QStringLiteral("sweep"), arc.sweep}, {QStringLiteral("rotation"), arc.rotation}};
}

} // namespace md3e
