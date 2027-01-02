#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class TimePickerSelectionMode : public QObject {
    Q_OBJECT
    QML_ELEMENT

  public:
    enum Mode { Hour = 0, Minute = 1 };
    Q_ENUM(Mode)
};

} // namespace md3e
