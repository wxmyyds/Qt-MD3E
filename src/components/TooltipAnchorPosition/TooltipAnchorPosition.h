#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class TooltipAnchorPosition : public QObject {
    Q_OBJECT
    QML_ELEMENT

  public:
    enum Position { Above = 0, Below = 1, Left = 2, Right = 3, Start = 4, End = 5 };
    Q_ENUM(Position)
};

} // namespace md3e
