#pragma once

#include "../Button/ButtonBase.h"

namespace md3e {

class FilledTonalButton : public ButtonBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit FilledTonalButton(QQuickItem *parent = nullptr) : ButtonBase(Variant::Tonal, parent) {}
};

} // namespace md3e
