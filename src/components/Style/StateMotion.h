#pragma once

#include <QEasingCurve>
#include <QJSValue>
#include <QPointF>
#include <QVariant>

namespace md3e::detail {

// Both spatial springs and search motion specs store successive cubic segments
// as control point pairs followed by the segment endpoint (six numbers each).
inline QEasingCurve stateMotionCurve(QEasingCurve::Type type, const QVariant &curve)
{
    QEasingCurve easing(type);
    if (type != QEasingCurve::BezierSpline)
        return easing;
    const QVariantList points = curve.metaType() == QMetaType::fromType<QJSValue>()
        ? curve.value<QJSValue>().toVariant().toList() : curve.toList();
    const auto point = [&points](qsizetype i) {
        return QPointF(points.at(i).toReal(), points.at(i + 1).toReal());
    };
    for (qsizetype i = 0; i + 5 < points.size(); i += 6)
        easing.addCubicBezierSegment(point(i), point(i + 2), point(i + 4));
    return easing;
}

} // namespace md3e::detail
