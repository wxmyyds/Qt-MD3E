#pragma once

#include "../HorizontalFloatingToolbar/FloatingToolbarLayout.h"

namespace md3e {

class VerticalFloatingToolbar : public FloatingToolbarLayout {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit VerticalFloatingToolbar(QQuickItem *parent = nullptr);
};

} // namespace md3e
