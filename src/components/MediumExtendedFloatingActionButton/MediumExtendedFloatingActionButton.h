#pragma once

#include "../ExtendedFloatingActionButton/ExtendedFabBase.h"

namespace md3e {

class MediumExtendedFloatingActionButton : public ExtendedFabBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit MediumExtendedFloatingActionButton(QQuickItem *parent = nullptr)
        : ExtendedFabBase("fab.extendedSizes.medium", parent) {}
};

} // namespace md3e
