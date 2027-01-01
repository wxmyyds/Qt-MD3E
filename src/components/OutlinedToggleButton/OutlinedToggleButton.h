#pragma once

#include "../ToggleButton/ToggleButtonBase.h"

namespace md3e {

class OutlinedToggleButton : public ToggleButtonBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit OutlinedToggleButton(QQuickItem *parent = nullptr) : ToggleButtonBase(Variant::Outlined, parent) {}
};

} // namespace md3e
