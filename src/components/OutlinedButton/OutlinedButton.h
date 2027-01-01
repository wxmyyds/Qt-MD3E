#pragma once

#include "../Button/ButtonBase.h"

namespace md3e {

class OutlinedButton : public ButtonBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit OutlinedButton(QQuickItem *parent = nullptr) : ButtonBase(Variant::Outlined, parent) {}
};

} // namespace md3e
