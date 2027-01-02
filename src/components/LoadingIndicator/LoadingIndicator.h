#pragma once

#include "LoadingIndicatorBase.h"
#include <QtQml/qqmlregistration.h>

namespace md3e {

class LoadingIndicator : public LoadingIndicatorBase {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QColor color READ indicatorColor WRITE setIndicatorColor NOTIFY colorChanged FINAL)

  public:
    explicit LoadingIndicator(QQuickItem *parent = nullptr);

  signals:
    void colorChanged();
};

} // namespace md3e
