#pragma once

#include "FabSurfaceBase.h"

namespace md3e {

class FloatingActionButton : public FabSurfaceBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit FloatingActionButton(QQuickItem *parent = nullptr)
        : FabSurfaceBase("fab.sizes.fab", parent) {}
};

} // namespace md3e
