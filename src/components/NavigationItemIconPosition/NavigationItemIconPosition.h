#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class NavigationItemIconPosition : public QObject {
    Q_OBJECT
    QML_ELEMENT

  public:
    enum Position { Top = 0, Start = 1 };
    Q_ENUM(Position)
};

} // namespace md3e
