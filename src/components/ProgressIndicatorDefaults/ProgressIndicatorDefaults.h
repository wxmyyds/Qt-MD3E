#pragma once

#include <QColor>
#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class ProgressIndicatorDefaults : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(QColor linearColor READ linearColor NOTIFY linearColorChanged FINAL)
    Q_PROPERTY(QColor circularColor READ circularColor NOTIFY circularColorChanged FINAL)
    Q_PROPERTY(QColor linearTrackColor READ linearTrackColor NOTIFY linearTrackColorChanged FINAL)
    Q_PROPERTY(QColor circularDeterminateTrackColor READ circularDeterminateTrackColor NOTIFY circularDeterminateTrackColorChanged FINAL)
    Q_PROPERTY(QColor circularIndeterminateTrackColor READ circularIndeterminateTrackColor CONSTANT FINAL)
    Q_PROPERTY(qreal circularStrokeWidth READ circularStrokeWidth NOTIFY circularStrokeWidthChanged FINAL)
    Q_PROPERTY(int linearStrokeCap READ linearStrokeCap CONSTANT FINAL)
    Q_PROPERTY(int circularDeterminateStrokeCap READ circularDeterminateStrokeCap CONSTANT FINAL)
    Q_PROPERTY(int circularIndeterminateStrokeCap READ circularIndeterminateStrokeCap CONSTANT FINAL)
    Q_PROPERTY(qreal linearTrackStopIndicatorSize READ linearTrackStopIndicatorSize NOTIFY linearTrackStopIndicatorSizeChanged FINAL)
    Q_PROPERTY(qreal linearIndicatorTrackGapSize READ linearIndicatorTrackGapSize NOTIFY linearIndicatorTrackGapSizeChanged FINAL)
    Q_PROPERTY(qreal circularIndicatorTrackGapSize READ circularIndicatorTrackGapSize NOTIFY circularIndicatorTrackGapSizeChanged FINAL)

  public:
    enum StrokeCap { Round = 0, Butt = 1 };
    Q_ENUM(StrokeCap)

    explicit ProgressIndicatorDefaults(QObject *parent = nullptr);

    QColor linearColor() const { return m_color; }
    QColor circularColor() const { return m_color; }
    QColor linearTrackColor() const { return m_trackColor; }
    QColor circularDeterminateTrackColor() const { return m_trackColor; }
    QColor circularIndeterminateTrackColor() const { return Qt::transparent; }
    qreal circularStrokeWidth() const { return m_strokeWidth; }
    int linearStrokeCap() const { return Round; }
    int circularDeterminateStrokeCap() const { return Round; }
    int circularIndeterminateStrokeCap() const { return Round; }
    qreal linearTrackStopIndicatorSize() const { return m_stopSize; }
    qreal linearIndicatorTrackGapSize() const { return m_gapSize; }
    qreal circularIndicatorTrackGapSize() const { return m_gapSize; }

  signals:
    void linearColorChanged();
    void circularColorChanged();
    void linearTrackColorChanged();
    void circularDeterminateTrackColorChanged();
    void circularStrokeWidthChanged();
    void linearTrackStopIndicatorSizeChanged();
    void linearIndicatorTrackGapSizeChanged();
    void circularIndicatorTrackGapSizeChanged();

  private:
    void refresh();

    QColor m_color;
    QColor m_trackColor;
    qreal m_strokeWidth = 0;
    qreal m_stopSize = 0;
    qreal m_gapSize = 0;
};

} // namespace md3e
