#pragma once

#include "../PrimaryTabRow/TabStrip.h"

namespace md3e {

class SecondaryScrollableTabRow : public ScrollableTabStrip {
    Q_OBJECT
    QML_ELEMENT
  public:
    explicit SecondaryScrollableTabRow(QQuickItem *parent = nullptr) : ScrollableTabStrip(false, parent) {}
};

} // namespace md3e
