#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class WideNavigationRailValue : public QObject {
    Q_OBJECT
    QML_ELEMENT

  public:
    enum Value { Collapsed = 0, Expanded = 1 };
    Q_ENUM(Value)
};

} // namespace md3e
