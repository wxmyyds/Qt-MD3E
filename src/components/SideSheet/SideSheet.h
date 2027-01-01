#pragma once

#include "SideSheetPanel.h"
#include <QtQml/qqmlregistration.h>

namespace md3e {

class SideSheet : public SideSheetPanel {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(bool backHandlerEnabled READ backHandlerEnabled WRITE setBackHandlerEnabled NOTIFY backHandlerEnabledChanged FINAL)
  public:
    explicit SideSheet(QQuickItem *parent = nullptr);
};

} // namespace md3e
