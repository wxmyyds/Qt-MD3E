#pragma once

#include "TabStrip.h"

namespace md3e {

class PrimaryTabRow : public TabStrip {
    Q_OBJECT
    QML_ELEMENT
  public:
    explicit PrimaryTabRow(QQuickItem *parent = nullptr) : TabStrip(true, false, parent) {}
};

} // namespace md3e
