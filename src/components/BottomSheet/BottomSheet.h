#pragma once

#include "SheetPanel.h"
#include <QtQml/qqmlregistration.h>

namespace md3e {

class BottomSheet : public SheetPanel {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal maxWidth READ maxWidth WRITE setMaxWidth NOTIFY maxWidthChanged FINAL)
    Q_PROPERTY(bool gesturesEnabled READ gestures WRITE setGestures NOTIFY gesturesEnabledChanged FINAL)
    Q_PROPERTY(qreal shadowElevation READ shadow WRITE setShadow NOTIFY shadowElevationChanged FINAL)
    Q_PROPERTY(bool backHandlerEnabled READ backHandlerEnabled WRITE setBackHandlerEnabled NOTIFY backHandlerEnabledChanged FINAL)
  public:
    explicit BottomSheet(QQuickItem *parent = nullptr);
  signals:
    void maxWidthChanged();
    void gesturesEnabledChanged();
};

} // namespace md3e
