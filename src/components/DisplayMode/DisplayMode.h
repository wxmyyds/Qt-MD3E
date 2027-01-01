#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class DisplayMode : public QObject {
    Q_OBJECT
    QML_ELEMENT

  public:
    enum Mode { Picker = 0, Input = 1 };
    Q_ENUM(Mode)
};

} // namespace md3e
