#pragma once

#include "IconButtonBase.h"

namespace md3e {

class IconButton : public IconButtonBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit IconButton(QQuickItem *parent = nullptr) : IconButtonBase(Variant::Standard, parent) {}
};

} // namespace md3e
