#pragma once

#include "../IconToggleButton/IconToggleButtonBase.h"

namespace md3e {

class FilledTonalIconToggleButton : public IconToggleButtonBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit FilledTonalIconToggleButton(QQuickItem *parent = nullptr) : IconToggleButtonBase(Variant::Tonal, parent) {}
};

} // namespace md3e
