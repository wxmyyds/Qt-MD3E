#pragma once

#include "../FloatingActionButton/FabSurfaceBase.h"

namespace md3e {

class MediumFloatingActionButton : public FabSurfaceBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit MediumFloatingActionButton(QQuickItem *parent = nullptr)
        : FabSurfaceBase("fab.sizes.medium", parent) {}
};

} // namespace md3e
