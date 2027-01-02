#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class FloatingToolbarVerticalFabPosition : public QObject {
    Q_OBJECT
    QML_ELEMENT

  public:
    enum Position { Top, Bottom };
    Q_ENUM(Position)
};

} // namespace md3e
