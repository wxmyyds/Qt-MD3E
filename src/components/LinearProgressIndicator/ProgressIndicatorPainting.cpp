#include "ProgressIndicatorBase.h"

#include <QPainter>
#include <QPainterPath>
#include <QtMath>

#include <cmath>

namespace md3e {
namespace {

constexpr qreal turn = 2 * M_PI;

void drawBar(QPainter &painter, qreal x0, qreal x1, qreal y, qreal amplitude, qreal wavelength, qreal phase)
{
    if (x1 < x0)
        return;
    if (x1 - x0 < 0.05 || amplitude <= 0.05) {
        // A zero-length path has no stroke. Retain the round start dot at 0%.
        painter.drawLine(QLineF(x0, y, x1 - x0 < 0.05 ? x0 + 0.01 : x1, y));
        return;
    }
    const qreal step = qBound<qreal>(0.75, wavelength / 24, 1.5);
    const qreal k = turn / wavelength;
    const auto offset = [=](qreal x) { return y + amplitude * std::sin(k * (x + phase * wavelength)); };
    QPainterPath path;
    path.moveTo(x0, offset(x0));
    for (qreal x = x0 + step; x < x1; x += step)
        path.lineTo(x, offset(x));
    path.lineTo(x1, offset(x1));
    painter.drawPath(path);
}

void drawArc(QPainter &painter, const QRectF &bounds, qreal start, qreal sweep)
{
    if (sweep >= turn) {
        painter.drawEllipse(bounds);
        return;
    }
    QPainterPath path;
    path.arcMoveTo(bounds, -qRadiansToDegrees(start));
    path.arcTo(bounds, -qRadiansToDegrees(start), -qRadiansToDegrees(sweep));
    painter.drawPath(path);
}

} // namespace

void ProgressIndicatorBase::paint(QPainter *painter)
{
    if (!valid() || width() <= 0 || height() <= 0)
        return;
    painter->save();
    painter->setRenderHint(QPainter::Antialiasing);
    painter->setBrush(Qt::NoBrush);
    if (isCircular())
        paintCircular(*painter);
    else
        paintLinear(*painter);
    painter->restore();
}

void ProgressIndicatorBase::paintLinear(QPainter &painter) const
{
    const qreal w = width();
    const qreal cy = height() / 2;
    const qreal active = qMin(height(), strokeWidth());
    const qreal track = qMin(height(), trackStrokeWidth());
    const qreal activeCap = buttCap() ? 0 : active / 2;
    const qreal trackCap = buttCap() ? 0 : track / 2;
    if (w <= qMax(activeCap, trackCap) * 2)
        return;
    const qreal amplitude = qMin((height() - active) / 2, peakWavePx()) * currentAmplitude();
    const qreal wave = qMax<qreal>(4, wavelength());
    const bool drawTrack = track > 0 && trackColor().alpha() > 0;
    const auto cap = buttCap() ? Qt::FlatCap : Qt::RoundCap;
    const QPen activePen(color(), active, Qt::SolidLine, cap, Qt::RoundJoin);
    const QPen trackPen(trackColor(), track, Qt::SolidLine, cap, Qt::RoundJoin);
    const qreal separation = activeCap + gapSize() + trackCap;
    if (m_mirrored) {
        painter.translate(w, 0);
        painter.scale(-1, 1);
    }

    if (playingIndeterminate()) {
        const auto fractions = ProgressMath::linearBars(cycleMs(), drawSecondLine());
        std::array<ProgressMath::Bar, 2> bars;
        int count = 0;
        // The leading bar comes first. Walk the track backwards so each
        // remaining piece is drawn exactly once between the moving bars.
        qreal cursor = w - trackCap;
        painter.setPen(trackPen);
        for (const auto &fraction : fractions) {
            const qreal tail = fraction.tail * w;
            const qreal head = fraction.head * w;
            if (head <= tail || head < activeCap)
                continue;
            const qreal x0 = qBound(activeCap, tail, w - activeCap);
            const qreal x1 = qBound(activeCap, head, w - activeCap);
            bars[count++] = {x0, x1};
            if (drawTrack && head < w - activeCap && cursor > x1 + separation)
                painter.drawLine(QLineF(x1 + separation, cy, cursor, cy));
            cursor = tail <= activeCap ? -1 : x0 - separation;
        }
        if (drawTrack && cursor >= trackCap)
            painter.drawLine(QLineF(trackCap, cy, qMax(trackCap + 0.01, cursor), cy));
        painter.setPen(activePen);
        for (int i = 0; i < count; ++i)
            drawBar(painter, bars[i].tail, bars[i].head, cy, amplitude, wave, wavePhase());
        return;
    }

    const qreal progress = displayedProgress();
    const bool showActive = !buttCap() || progress > 0;
    const qreal end = showActive ? qBound(activeCap, progress * w, w - activeCap) : 0;
    const qreal trackStart = showActive ? end + separation : trackCap;
    const qreal trackEnd = w - trackCap;
    if (drawTrack && progress < 1 && trackEnd >= trackStart) {
        painter.setPen(trackPen);
        painter.drawLine(QLineF(trackStart, cy, qMax(trackStart + 0.01, trackEnd), cy));
    }
    if (showActive) {
        painter.setPen(activePen);
        drawBar(painter, activeCap, end, cy, amplitude, wave, wavePhase());
    }
    if (!drawStopIndicator() || stopSize() <= 0 || progress >= 1)
        return;
    qreal size = qMin(track > 0 ? track : active, stopSize() * handoffFraction());
    const qreal offset = qBound<qreal>(0, (track - size) / 2, 6);
    qreal x = w - size - offset;
    const qreal activeRight = showActive ? end + activeCap : 0;
    if (x <= activeRight) {
        size = qMax<qreal>(0, size - (activeRight - x));
        x = activeRight;
    }
    if (size > 0.1) {
        painter.setPen(Qt::NoPen);
        painter.setBrush(color());
        const QRectF stop(x, cy - size / 2, size, size);
        if (buttCap())
            painter.drawRect(stop);
        else
            painter.drawEllipse(stop);
    }
}

void ProgressIndicatorBase::paintCircular(QPainter &painter) const
{
    const qreal side = qMin(width(), height());
    const QPointF center(width() / 2, height() / 2);
    const qreal scale = circularNominalSize() > 0 ? side / circularNominalSize() : 1;
    const qreal active = qMin(side * 0.45, strokeWidth() * scale);
    const qreal track = qMin(side * 0.45, trackStrokeWidth() * scale);
    const qreal activeCap = buttCap() ? 0 : active / 2;
    const qreal trackCap = buttCap() ? 0 : track / 2;
    const qreal outer = (side - qMax(active, track)) / 2;
    // Reserve the full crest even while the wave collapses at either end.
    const qreal peak = isWavy() ? qMin(qMax<qreal>(0, outer - 1), peakWavePx() * scale) : 0;
    const qreal amplitude = peak * currentAmplitude();
    const qreal radius = outer - peak;
    if (radius <= 1)
        return;
    ProgressMath::Arc arc{clampedProgress(), 0};
    if (!determinate()) {
        arc = ProgressMath::circularArc(cycleMs());
    } else if (m_stage == EnterDeterminate) {
        arc.sweep = m_startArc.sweep + (clampedProgress() - m_startArc.sweep) * m_fraction;
        arc.rotation = std::fmod(m_startArc.rotation + (360 - m_startArc.rotation) * m_fraction, 360);
    }
    const bool showActive = !determinate() || m_stage == EnterDeterminate || !buttCap() || arc.sweep > 0;
    const qreal start = qDegreesToRadians(arc.rotation - 90);
    const qreal sweep = arc.sweep * turn;
    const qreal gap = (activeCap + gapSize() * scale + trackCap) / radius;
    const auto cap = buttCap() ? Qt::FlatCap : Qt::RoundCap;
    const QRectF bounds(center.x() - radius, center.y() - radius, radius * 2, radius * 2);
    if (track > 0 && trackColor().alpha() > 0) {
        painter.setPen(QPen(trackColor(), track, Qt::SolidLine, cap, Qt::RoundJoin));
        if (!showActive)
            painter.drawEllipse(bounds);
        else if (arc.sweep < 0.999 && turn - sweep > 2 * gap)
            drawArc(painter, bounds, start + sweep + gap, turn - sweep - 2 * gap);
    }
    if (!showActive)
        return;
    painter.setPen(QPen(color(), active, Qt::SolidLine, cap, Qt::RoundJoin));
    const qreal phase = wavePhase() * turn;
    if (sweep <= 0.003) {
        const qreal r = radius + amplitude * std::cos(phase);
        const QPointF point = center + QPointF(r * std::cos(start), r * std::sin(start));
        const qreal dotRadius = qMax<qreal>(0.5, active / 2);
        painter.setPen(Qt::NoPen);
        painter.setBrush(color());
        painter.drawEllipse(point, dotRadius, dotRadius);
    } else if (amplitude <= 0.05) {
        drawArc(painter, bounds, start, sweep);
    } else {
        const qreal wave = qMax<qreal>(4, wavelength() * scale);
        const int count = qMax(5, qRound(turn * radius / wave));
        const int steps = qMax(36, qCeil(sweep * radius * 1.2));
        const bool closed = arc.sweep >= 0.999;
        QPainterPath path;
        path.reserve(steps + 1);
        for (int i = 0; i <= (closed ? steps - 1 : steps); ++i) {
            const qreal angle = i * sweep / steps;
            const qreal r = radius + amplitude * std::cos(count * angle + phase);
            const QPointF point = center + QPointF(r * std::cos(start + angle), r * std::sin(start + angle));
            if (i == 0)
                path.moveTo(point);
            else
                path.lineTo(point);
        }
        if (closed)
            path.closeSubpath();
        painter.drawPath(path);
    }
}

} // namespace md3e
