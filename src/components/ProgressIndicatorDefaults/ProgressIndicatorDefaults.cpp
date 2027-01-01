#include "ProgressIndicatorDefaults.h"

#include <QQmlEngine>

#include "Appearance.h"

namespace md3e {

ProgressIndicatorDefaults::ProgressIndicatorDefaults(QObject *parent) : QObject(parent)
{
    refresh();
    connect(Appearance::instance(), &Appearance::tokensChanged, this, &ProgressIndicatorDefaults::refresh);
}

void ProgressIndicatorDefaults::refresh()
{
    const auto color = Appearance::token("progressIndicator.indicatorColor").value<QColor>();
    if (m_color != color) {
        m_color = color;
        emit linearColorChanged();
        emit circularColorChanged();
    }
    const auto track = Appearance::token("progressIndicator.trackColor").value<QColor>();
    if (m_trackColor != track) {
        m_trackColor = track;
        emit linearTrackColorChanged();
        emit circularDeterminateTrackColorChanged();
    }
    const qreal width = Appearance::token("progressIndicator.activeThickness").toReal();
    if (m_strokeWidth != width) {
        m_strokeWidth = width;
        emit circularStrokeWidthChanged();
    }
    const qreal stop = Appearance::token("progressIndicator.stopSize").toReal();
    if (m_stopSize != stop) {
        m_stopSize = stop;
        emit linearTrackStopIndicatorSizeChanged();
    }
    const qreal gap = Appearance::token("progressIndicator.gapSize").toReal();
    if (m_gapSize != gap) {
        m_gapSize = gap;
        emit linearIndicatorTrackGapSizeChanged();
        emit circularIndicatorTrackGapSizeChanged();
    }
}

} // namespace md3e
