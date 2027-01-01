#pragma once

#include "../PrimaryTabRow/TabStrip.h"

namespace md3e {

class PrimaryScrollableTabRow : public ScrollableTabStrip {
    Q_OBJECT
    QML_ELEMENT
  public:
    explicit PrimaryScrollableTabRow(QQuickItem *parent = nullptr) : ScrollableTabStrip(true, parent) {}
};

} // namespace md3e
