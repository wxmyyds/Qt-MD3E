#pragma once

#include "ToggleButtonBase.h"

namespace md3e {

class ToggleButton : public ToggleButtonBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit ToggleButton(QQuickItem *parent = nullptr) : ToggleButtonBase(Variant::Filled, parent) {}
};

} // namespace md3e
