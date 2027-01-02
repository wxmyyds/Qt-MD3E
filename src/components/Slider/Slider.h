#pragma once

#include "SliderControl.h"

namespace md3e {

class Slider : public SingleSlider {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit Slider(QQuickItem *parent = nullptr) : SingleSlider(Horizontal, parent) {}
};

} // namespace md3e
