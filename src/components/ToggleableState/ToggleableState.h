#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class ToggleableState : public QObject {
    Q_OBJECT
    QML_ELEMENT

  public:
    enum State { On = 0, Off = 1, Indeterminate = 2 };
    Q_ENUM(State)
};

} // namespace md3e
