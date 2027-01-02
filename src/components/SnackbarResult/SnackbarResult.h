#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class SnackbarResult : public QObject {
    Q_OBJECT
    QML_ELEMENT

  public:
    enum Result { Dismissed, ActionPerformed };
    Q_ENUM(Result)
};

} // namespace md3e
