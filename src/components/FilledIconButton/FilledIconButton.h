#pragma once

#include "../IconButton/IconButtonBase.h"

namespace md3e {

class FilledIconButton : public IconButtonBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit FilledIconButton(QQuickItem *parent = nullptr) : IconButtonBase(Variant::Filled, parent) {}
};

} // namespace md3e
