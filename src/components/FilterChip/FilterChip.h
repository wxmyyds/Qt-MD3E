#pragma once

#include "SelectableChipBase.h"

namespace md3e {

class FilterChip : public SelectableChipBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit FilterChip(QQuickItem *parent = nullptr) : SelectableChipBase(Filter, parent) {}
};

} // namespace md3e
