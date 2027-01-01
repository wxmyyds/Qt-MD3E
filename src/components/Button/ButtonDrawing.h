#pragma once

#include <QPainterPath>
#include <QVariantAnimation>

#include <array>

namespace md3e::button {

using Corners = std::array<qreal, 4>;

inline QPainterPath outline(const QRectF &rect, Corners radii, qreal adjustment = 0)
{
    if (rect.isEmpty())
        return {};
    const qreal limit = qMin(rect.width(), rect.height()) / 2;
    for (auto &r : radii)
        r = qBound<qreal>(0, r + adjustment, limit);
    const auto [tl, tr, br, bl] = radii;
    const qreal x = rect.left(), y = rect.top(), right = rect.right(), bottom = rect.bottom();
    QPainterPath path;
    path.moveTo(x + tl, y);
    path.lineTo(right - tr, y);
    if (tr > 0)
        path.arcTo(right - 2 * tr, y, 2 * tr, 2 * tr, 90, -90);
    path.lineTo(right, bottom - br);
    if (br > 0)
        path.arcTo(right - 2 * br, bottom - 2 * br, 2 * br, 2 * br, 0, -90);
    path.lineTo(x + bl, bottom);
    if (bl > 0)
        path.arcTo(x, bottom - 2 * bl, 2 * bl, 2 * bl, -90, -90);
    path.lineTo(x, y + tl);
    if (tl > 0)
        path.arcTo(x, y, 2 * tl, 2 * tl, 180, -90);
    path.closeSubpath();
    return path;
}

inline void animate(QVariantAnimation &animation, QObject *motion, const QVariant &from, const QVariant &to)
{
    const auto type = QEasingCurve::Type(motion->property("type").toInt());
    QEasingCurve easing(type);
    if (type == QEasingCurve::BezierSpline) {
        const auto curve = motion->property("bezierCurve").toList();
        for (qsizetype i = 0; i + 5 < curve.size(); i += 6)
            easing.addCubicBezierSegment({curve[i].toReal(), curve[i + 1].toReal()},
                                          {curve[i + 2].toReal(), curve[i + 3].toReal()},
                                          {curve[i + 4].toReal(), curve[i + 5].toReal()});
    }
    // Setting endpoints on a stopped animation can itself emit valueChanged.
    {
        QSignalBlocker blocker(&animation);
        animation.setDuration(qMax(0, motion->property("duration").toInt()));
        animation.setEasingCurve(easing);
        animation.setStartValue(from);
        animation.setEndValue(to);
        animation.setCurrentTime(0);
    }
    animation.start();
}

} // namespace md3e::button
