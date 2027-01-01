#pragma once

#include "../Button/ButtonBase.h"

namespace md3e {

class TextButton : public ButtonBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit TextButton(QQuickItem *parent = nullptr) : ButtonBase(Variant::Text, parent) {}
};

} // namespace md3e
