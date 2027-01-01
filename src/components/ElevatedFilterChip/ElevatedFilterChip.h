#pragma once

#include "../FilterChip/SelectableChipBase.h"

namespace md3e {

class ElevatedFilterChip : public SelectableChipBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit ElevatedFilterChip(QQuickItem *parent = nullptr) : SelectableChipBase(Elevated, parent) {}
};

} // namespace md3e
