#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class FloatingToolbarExitDirection : public QObject {
    Q_OBJECT
    QML_ELEMENT

  public:
    enum Direction { Bottom, Top, Start, End };
    Q_ENUM(Direction)
};

} // namespace md3e
