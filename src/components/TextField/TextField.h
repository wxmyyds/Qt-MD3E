#pragma once

#include "FieldControl.h"
#include <QtQml/qqmlregistration.h>

namespace md3e {

class TextField : public FieldControl {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit TextField(QQuickItem *parent = nullptr);
};

} // namespace md3e
