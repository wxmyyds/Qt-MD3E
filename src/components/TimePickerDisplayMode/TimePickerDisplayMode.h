#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class TimePickerDisplayMode : public QObject {
    Q_OBJECT
    QML_ELEMENT

  public:
    enum Mode { Picker = 0, Input = 1, Scroll = 2 };
    Q_ENUM(Mode)
};

} // namespace md3e
