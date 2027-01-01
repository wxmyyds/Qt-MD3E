#pragma once

#include "../ToggleButton/ToggleButtonBase.h"

namespace md3e {

class FilledTonalToggleButton : public ToggleButtonBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit FilledTonalToggleButton(QQuickItem *parent = nullptr) : ToggleButtonBase(Variant::Tonal, parent) {}
};

} // namespace md3e
