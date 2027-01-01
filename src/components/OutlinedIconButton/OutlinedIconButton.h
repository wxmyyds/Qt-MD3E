#pragma once

#include "../IconButton/IconButtonBase.h"

namespace md3e {

class OutlinedIconButton : public IconButtonBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit OutlinedIconButton(QQuickItem *parent = nullptr) : IconButtonBase(Variant::Outlined, parent) {}
};

} // namespace md3e
