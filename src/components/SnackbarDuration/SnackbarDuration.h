#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class SnackbarDuration : public QObject {
    Q_OBJECT
    QML_ELEMENT

  public:
    enum Duration { Short, Long, Indefinite };
    Q_ENUM(Duration)
};

} // namespace md3e
