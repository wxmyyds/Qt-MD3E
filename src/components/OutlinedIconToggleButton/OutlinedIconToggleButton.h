#pragma once

#include "../IconToggleButton/IconToggleButtonBase.h"

namespace md3e {

class OutlinedIconToggleButton : public IconToggleButtonBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit OutlinedIconToggleButton(QQuickItem *parent = nullptr) : IconToggleButtonBase(Variant::Outlined, parent) {}
};

} // namespace md3e
