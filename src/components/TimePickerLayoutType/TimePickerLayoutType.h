#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class TimePickerLayoutType : public QObject {
    Q_OBJECT
    QML_ELEMENT

  public:
    enum Type { Horizontal = 0, Vertical = 1 };
    Q_ENUM(Type)
};

} // namespace md3e
