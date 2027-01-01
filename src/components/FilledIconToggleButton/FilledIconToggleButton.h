#pragma once

#include "../IconToggleButton/IconToggleButtonBase.h"

namespace md3e {

class FilledIconToggleButton : public IconToggleButtonBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit FilledIconToggleButton(QQuickItem *parent = nullptr) : IconToggleButtonBase(Variant::Filled, parent) {}
};

} // namespace md3e
