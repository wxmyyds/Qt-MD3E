#pragma once

#include "../PrimaryTabRow/TabStrip.h"

namespace md3e {

class SecondaryTabRow : public TabStrip {
    Q_OBJECT
    QML_ELEMENT
  public:
    explicit SecondaryTabRow(QQuickItem *parent = nullptr) : TabStrip(false, false, parent) {}
};

} // namespace md3e
