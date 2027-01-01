#pragma once

#include "../ExtendedFloatingActionButton/ExtendedFabBase.h"

namespace md3e {

class LargeExtendedFloatingActionButton : public ExtendedFabBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit LargeExtendedFloatingActionButton(QQuickItem *parent = nullptr)
        : ExtendedFabBase("fab.extendedSizes.large", parent) {}
};

} // namespace md3e
