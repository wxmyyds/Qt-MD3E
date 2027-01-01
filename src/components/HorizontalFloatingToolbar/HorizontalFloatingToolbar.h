#pragma once

#include "../HorizontalFloatingToolbar/FloatingToolbarLayout.h"

namespace md3e {

class HorizontalFloatingToolbar : public FloatingToolbarLayout {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit HorizontalFloatingToolbar(QQuickItem *parent = nullptr);
};

} // namespace md3e
