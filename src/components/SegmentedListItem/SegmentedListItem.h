#pragma once

#include "../ListItem/ListItemBase.h"

namespace md3e {

class SegmentedListItem : public ListItemBase {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(md3e::ListItemShapes *shapes READ shapes WRITE setShapes NOTIFY shapesChanged REQUIRED FINAL)

  public:
    explicit SegmentedListItem(QQuickItem *parent = nullptr);
};

} // namespace md3e
