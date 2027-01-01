#pragma once

#include "../IconButton/IconButtonBase.h"

namespace md3e {

class FilledTonalIconButton : public IconButtonBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit FilledTonalIconButton(QQuickItem *parent = nullptr) : IconButtonBase(Variant::Tonal, parent) {}
};

} // namespace md3e
