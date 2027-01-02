#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class FloatingToolbarHorizontalFabPosition : public QObject {
    Q_OBJECT
    QML_ELEMENT

  public:
    enum Position { Start, End };
    Q_ENUM(Position)
};

} // namespace md3e
