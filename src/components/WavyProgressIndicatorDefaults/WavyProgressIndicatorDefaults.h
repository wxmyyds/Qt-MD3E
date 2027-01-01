#pragma once

#include <QColor>
#include <QJSValue>
#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class WavyProgressIndicatorDefaults : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(QColor indicatorColor READ indicatorColor NOTIFY indicatorColorChanged FINAL)
    Q_PROPERTY(QColor trackColor READ trackColor NOTIFY trackColorChanged FINAL)
    Q_PROPERTY(qreal linearDeterminateWavelength READ linearDeterminateWavelength NOTIFY linearDeterminateWavelengthChanged FINAL)
    Q_PROPERTY(qreal linearIndeterminateWavelength READ linearIndeterminateWavelength NOTIFY linearIndeterminateWavelengthChanged FINAL)
    Q_PROPERTY(qreal linearContainerWidth READ linearContainerWidth NOTIFY linearContainerWidthChanged FINAL)
    Q_PROPERTY(qreal linearContainerHeight READ linearContainerHeight CONSTANT FINAL)
    Q_PROPERTY(qreal linearTrackStopIndicatorSize READ linearTrackStopIndicatorSize NOTIFY linearTrackStopIndicatorSizeChanged FINAL)
    Q_PROPERTY(qreal circularContainerSize READ circularContainerSize CONSTANT FINAL)
    Q_PROPERTY(qreal circularWavelength READ circularWavelength NOTIFY circularWavelengthChanged FINAL)
    Q_PROPERTY(qreal linearIndicatorTrackGapSize READ linearIndicatorTrackGapSize NOTIFY linearIndicatorTrackGapSizeChanged FINAL)
    Q_PROPERTY(qreal circularIndicatorTrackGapSize READ circularIndicatorTrackGapSize NOTIFY circularIndicatorTrackGapSizeChanged FINAL)
    Q_PROPERTY(QJSValue indicatorAmplitude READ indicatorAmplitude CONSTANT FINAL)

  public:
    explicit WavyProgressIndicatorDefaults(QObject *parent = nullptr);

    QColor indicatorColor() const { return m_color; }
    QColor trackColor() const { return m_trackColor; }
    qreal linearDeterminateWavelength() const { return m_linearWavelength; }
    qreal linearIndeterminateWavelength() const { return m_linearIndeterminateWavelength; }
    qreal linearContainerWidth() const { return m_width; }
    qreal linearContainerHeight() const { return 10; }
    qreal linearTrackStopIndicatorSize() const { return m_stopSize; }
    qreal circularContainerSize() const { return 48; }
    qreal circularWavelength() const { return m_circularWavelength; }
    qreal linearIndicatorTrackGapSize() const { return m_gapSize; }
    qreal circularIndicatorTrackGapSize() const { return m_gapSize; }
    QJSValue indicatorAmplitude() const { return amplitudeCallback(this); }

    static qreal amplitudeForProgress(qreal progress) { return progress <= 0.1 || progress >= 0.95 ? 0 : 1; }
    static QJSValue amplitudeCallback(const QObject *receiver);

  signals:
    void indicatorColorChanged();
    void trackColorChanged();
    void linearDeterminateWavelengthChanged();
    void linearIndeterminateWavelengthChanged();
    void linearContainerWidthChanged();
    void linearTrackStopIndicatorSizeChanged();
    void circularWavelengthChanged();
    void linearIndicatorTrackGapSizeChanged();
    void circularIndicatorTrackGapSizeChanged();

  private:
    void refresh();

    QColor m_color;
    QColor m_trackColor;
    qreal m_linearWavelength = 0;
    qreal m_linearIndeterminateWavelength = 0;
    qreal m_circularWavelength = 0;
    qreal m_width = 0;
    qreal m_stopSize = 0;
    qreal m_gapSize = 0;
};

} // namespace md3e
