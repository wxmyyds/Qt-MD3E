#pragma once

#include "../BottomSheet/SheetPanel.h"
#include <QtQml/qqmlregistration.h>

namespace md3e {

class ModalBottomSheet : public SheetPanel {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal sheetMaxWidth READ maxWidth WRITE setMaxWidth NOTIFY sheetMaxWidthChanged FINAL)
    Q_PROPERTY(bool sheetGesturesEnabled READ gestures WRITE setGestures NOTIFY sheetGesturesEnabledChanged FINAL)
    Q_PROPERTY(QColor scrimColor READ scrimColor WRITE setScrimColor NOTIFY scrimColorChanged FINAL)
    Q_PROPERTY(md3e::ModalBottomSheetProperties *properties READ properties WRITE setProperties NOTIFY propertiesChanged FINAL)
  public:
    explicit ModalBottomSheet(QQuickItem *parent = nullptr);
  signals:
    void sheetMaxWidthChanged();
    void sheetGesturesEnabledChanged();
};

} // namespace md3e
