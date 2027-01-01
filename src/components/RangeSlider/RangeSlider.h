#pragma once

#include "../Slider/SliderControl.h"

namespace md3e {

class RangeSlider : public SliderControl {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(md3e::RangeSliderState *state READ sliderState WRITE setSliderState NOTIFY sliderStateChanged REQUIRED FINAL)
    Q_PROPERTY(QObject *startThumbInteractionSource READ startThumbInteractionSource WRITE setStartThumbInteractionSource NOTIFY firstSourceChanged FINAL)
    Q_PROPERTY(QObject *endThumbInteractionSource READ endThumbInteractionSource WRITE setEndThumbInteractionSource NOTIFY lastSourceChanged FINAL)
    Q_PROPERTY(QQmlComponent *startThumb READ startThumb WRITE setStartThumb NOTIFY firstThumbChanged FINAL)
    Q_PROPERTY(QQmlComponent *endThumb READ endThumb WRITE setEndThumb NOTIFY lastThumbChanged FINAL)

  public:
    explicit RangeSlider(QQuickItem *parent = nullptr) : SliderControl(Range, parent) {}
    RangeSliderState *sliderState() const { return static_cast<RangeSliderState *>(scaleState()); }
    void setSliderState(RangeSliderState *state) { setScaleState(state); }
    QQmlComponent *startThumb() const { return thumbComponent(0); }
    QQmlComponent *endThumb() const { return thumbComponent(1); }
    void setStartThumb(QQmlComponent *thumb) { setThumbComponent(0, thumb); }
    void setEndThumb(QQmlComponent *thumb) { setThumbComponent(1, thumb); }
    QObject *startThumbInteractionSource() const { return interaction(0); }
    QObject *endThumbInteractionSource() const { return interaction(1); }
    void setStartThumbInteractionSource(QObject *source) { setInteraction(0, source); }
    void setEndThumbInteractionSource(QObject *source) { setInteraction(1, source); }

  signals:
    void valueChange(qreal startValue, qreal endValue);

  private:
    void notifyValue() override { emit valueChange(sliderState()->startValue(), sliderState()->endValue()); }
};

} // namespace md3e
