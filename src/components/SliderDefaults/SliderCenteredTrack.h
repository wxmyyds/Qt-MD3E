#pragma once

#include "SliderTrack.h"

namespace md3e {

class SliderCenteredTrack : public SliderTrack {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit SliderCenteredTrack(QQuickItem *parent = nullptr) : SliderTrack(parent)
    {
        setCentered(true);
    }
};

} // namespace md3e
