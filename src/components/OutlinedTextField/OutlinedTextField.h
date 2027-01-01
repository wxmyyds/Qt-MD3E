#pragma once

#include "../TextField/FieldControl.h"
#include <QtQml/qqmlregistration.h>

namespace md3e {

class OutlinedTextField : public FieldControl {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit OutlinedTextField(QQuickItem *parent = nullptr);
};

} // namespace md3e
