#pragma once

#include "IconToggleButtonBase.h"

namespace md3e {

class IconToggleButton : public IconToggleButtonBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit IconToggleButton(QQuickItem *parent = nullptr) : IconToggleButtonBase(Variant::Standard, parent) {}
};

} // namespace md3e
