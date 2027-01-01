#pragma once

#include "ButtonBase.h"

namespace md3e {

class Button : public ButtonBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit Button(QQuickItem *parent = nullptr) : ButtonBase(Variant::Filled, parent) {}
};

} // namespace md3e
