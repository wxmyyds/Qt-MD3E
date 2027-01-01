#pragma once

#include "../SideSheet/SideSheetPanel.h"
#include <QtQml/qqmlregistration.h>

namespace md3e {

class ModalSideSheet : public SideSheetPanel {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor scrimColor READ scrimColor WRITE setScrimColor NOTIFY scrimColorChanged FINAL)
    Q_PROPERTY(md3e::ModalBottomSheetProperties *properties READ properties WRITE setProperties NOTIFY propertiesChanged FINAL)
  public:
    explicit ModalSideSheet(QQuickItem *parent = nullptr);
};

} // namespace md3e
