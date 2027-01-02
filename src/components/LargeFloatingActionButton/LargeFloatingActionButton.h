#pragma once

#include "../FloatingActionButton/FabSurfaceBase.h"

namespace md3e {

class LargeFloatingActionButton : public FabSurfaceBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit LargeFloatingActionButton(QQuickItem *parent = nullptr)
        : FabSurfaceBase("fab.sizes.large", parent) {}
};

} // namespace md3e
