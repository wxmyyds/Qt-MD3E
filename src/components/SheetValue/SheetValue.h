#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

namespace md3e {

class SheetValue : public QObject {
    Q_OBJECT
    QML_ELEMENT

  public:
    enum Value { Hidden = 0, Expanded = 1, PartiallyExpanded = 2 };
    Q_ENUM(Value)
};

} // namespace md3e
