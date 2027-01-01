#pragma once

#include "../ExtendedFloatingActionButton/ExtendedFabBase.h"

namespace md3e {

class SmallExtendedFloatingActionButton : public ExtendedFabBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit SmallExtendedFloatingActionButton(QQuickItem *parent = nullptr)
        : ExtendedFabBase("fab.extendedSizes.small", parent) {}
};

} // namespace md3e
