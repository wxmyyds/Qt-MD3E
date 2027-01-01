#pragma once

#include "SliderParts.h"
#include "../RangeSliderState/RangeSliderState.h"
#include "../SliderState/SliderState.h"

#include <optional>

namespace md3e {

class SliderTrackCanvas;

class SliderTrack : public SliderPart {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(SliderState *sliderState READ sliderState WRITE setSliderState NOTIFY sliderStateChanged FINAL)
    Q_PROPERTY(RangeSliderState *rangeSliderState READ rangeSliderState WRITE setRangeSliderState NOTIFY rangeSliderStateChanged FINAL)
    Q_PROPERTY(bool centered READ centered WRITE setCentered NOTIFY centeredChanged FINAL)
    Q_PROPERTY(qreal thumbTrackGapSize READ thumbTrackGapSize WRITE setThumbTrackGapSize RESET resetThumbTrackGapSize NOTIFY thumbTrackGapSizeChanged FINAL)
    Q_PROPERTY(qreal trackInsideCornerSize READ trackInsideCornerSize WRITE setTrackInsideCornerSize RESET resetTrackInsideCornerSize NOTIFY trackInsideCornerSizeChanged FINAL)
    Q_PROPERTY(qreal trackCornerSize READ trackCornerSize WRITE setTrackCornerSize NOTIFY trackCornerSizeChanged FINAL)
    Q_PROPERTY(bool drawStopIndicator READ drawStopIndicator WRITE setDrawStopIndicator NOTIFY drawStopIndicatorChanged FINAL)
    Q_PROPERTY(bool drawTicks READ drawTicks WRITE setDrawTicks NOTIFY drawTicksChanged FINAL)
    Q_PROPERTY(QString insetIcon READ insetIcon WRITE setInsetIcon NOTIFY insetIconChanged FINAL)
    Q_PROPERTY(bool insetIconFilled READ insetIconFilled WRITE setInsetIconFilled NOTIFY insetIconFilledChanged FINAL)
    Q_PROPERTY(qreal _corner READ corner NOTIFY cornerChanged FINAL)
    Q_PROPERTY(qreal _centerPos READ centerPos NOTIFY segmentsChanged FINAL)
    Q_PROPERTY(qreal _endPos READ endPos NOTIFY segmentsChanged FINAL)
    Q_PROPERTY(qreal _endGap READ endGap NOTIFY segmentsChanged FINAL)
    Q_PROPERTY(QVariantMap _segments READ segments NOTIFY segmentsChanged FINAL)

  public:
    explicit SliderTrack(QQuickItem *parent = nullptr);
    SliderState *sliderState() const { return m_single; }
    void setSliderState(SliderState *value);
    RangeSliderState *rangeSliderState() const { return m_range; }
    void setRangeSliderState(RangeSliderState *value);
    bool centered() const { return m_centered; }
    void setCentered(bool value);
    qreal thumbTrackGapSize() const { return m_gap; }
    void setThumbTrackGapSize(qreal value);
    void resetThumbTrackGapSize();
    qreal trackInsideCornerSize() const { return m_inner; }
    void setTrackInsideCornerSize(qreal value);
    void resetTrackInsideCornerSize();
    qreal trackCornerSize() const { return m_outer; }
    void setTrackCornerSize(qreal value);
    bool drawStopIndicator() const { return m_stops; }
    void setDrawStopIndicator(bool value);
    bool drawTicks() const { return m_ticks; }
    void setDrawTicks(bool value);
    QString insetIcon() const { return m_iconText; }
    void setInsetIcon(const QString &value);
    bool insetIconFilled() const { return m_filled; }
    void setInsetIconFilled(bool value);
    qreal corner() const { return m_corner; }
    qreal centerPos() const { return m_center; }
    qreal endPos() const { return m_end; }
    qreal endGap() const { return m_endGap; }
    QVariantMap segments() const;

  signals:
    void sliderStateChanged();
    void rangeSliderStateChanged();
    void centeredChanged();
    void thumbTrackGapSizeChanged();
    void trackInsideCornerSizeChanged();
    void trackCornerSizeChanged();
    void drawStopIndicatorChanged();
    void drawTicksChanged();
    void insetIconChanged();
    void insetIconFilledChanged();
    void cornerChanged();
    void segmentsChanged();

  protected:
    void geometryChange(const QRectF &geometry, const QRectF &oldGeometry) override;

  private:
    void refresh();
    void refreshTokens();
    QQuickItem *makeSymbol();
    QPointer<SliderState> m_single;
    QPointer<RangeSliderState> m_range;
    SliderTrackCanvas *const m_canvas;
    QQuickItem *const m_symbol;
    QString m_iconText;
    qreal m_gap = 0, m_inner = 0, m_outer = -1;
    qreal m_corner = 0, m_center = 0, m_end = 0, m_endGap = 0;
    bool m_customGap = false, m_customInner = false;
    bool m_stops = true, m_ticks = true, m_filled = false, m_centered = false;
};

} // namespace md3e
