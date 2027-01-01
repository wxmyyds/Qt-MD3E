#pragma once

#include "../Button/ButtonBase.h"

namespace md3e {

class ElevatedButton : public ButtonBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit ElevatedButton(QQuickItem *parent = nullptr) : ButtonBase(Variant::Elevated, parent) {}
};

} // namespace md3e
