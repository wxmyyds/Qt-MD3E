#pragma once

#include "ExtendedFabBase.h"

namespace md3e {

class ExtendedFloatingActionButton : public ExtendedFabBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit ExtendedFloatingActionButton(QQuickItem *parent = nullptr)
        : ExtendedFabBase("fab.extendedSizes.baseline", parent) {}
};

} // namespace md3e
