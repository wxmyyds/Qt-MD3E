#pragma once

#include <QObject>
#include <QVariant>

#include <array>

namespace md3e {

// Internal timing curves. The paint path uses typed results, not QVariant
// containers; the two invokable views keep the item's math diagnostics usable.
class ProgressMath final : public QObject {
    Q_OBJECT

  public:
    using QObject::QObject;

    struct Bar { qreal tail, head; };
    struct Arc { qreal sweep, rotation; };

    static constexpr qreal secondHeadDelay = 650;
    static constexpr qreal firstTailEnd = 1250;
    static constexpr qreal linearDuration = 1750;

    Q_INVOKABLE static qreal cubicBezier(qreal x, qreal x1, qreal y1, qreal x2, qreal y2);
    Q_INVOKABLE static qreal standard(qreal t) { return cubicBezier(t, 0.2, 0, 0, 1); }
    Q_INVOKABLE static qreal emphasizedAccel(qreal t) { return cubicBezier(t, 0.3, 0, 0.8, 0.15); }
    Q_INVOKABLE static qreal emphasizedDecel(qreal t) { return cubicBezier(t, 0.05, 0.7, 0.1, 1); }

    static std::array<Bar, 2> linearBars(qreal cycleMs, bool drawSecond);
    static Arc circularArc(qreal cycleMs);

    Q_INVOKABLE QVariantList linearIndeterminateFractions(qreal cycleMs, bool drawSecond) const;
    Q_INVOKABLE QVariantMap circularIndeterminateState(qreal cycleMs) const;
};

} // namespace md3e
