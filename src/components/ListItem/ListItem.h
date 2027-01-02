#pragma once

#include "ListItemBase.h"

namespace md3e {

class ListItem : public ListItemBase {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(md3e::ListItemShapes *shapes READ shapes WRITE setShapes NOTIFY shapesChanged FINAL)

  public:
    explicit ListItem(QQuickItem *parent = nullptr);
};

} // namespace md3e
