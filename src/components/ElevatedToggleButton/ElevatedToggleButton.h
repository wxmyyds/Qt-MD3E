#pragma once

#include "../ToggleButton/ToggleButtonBase.h"

namespace md3e {

class ElevatedToggleButton : public ToggleButtonBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit ElevatedToggleButton(QQuickItem *parent = nullptr) : ToggleButtonBase(Variant::Elevated, parent) {}
};

} // namespace md3e
