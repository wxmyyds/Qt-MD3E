#pragma once

#include "../Slider/SliderControl.h"

namespace md3e {

class VerticalSlider : public SingleSlider {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit VerticalSlider(QQuickItem *parent = nullptr) : SingleSlider(Vertical, parent) {}
};

} // namespace md3e
