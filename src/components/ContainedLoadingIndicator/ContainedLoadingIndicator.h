#pragma once

#include "../LoadingIndicator/LoadingIndicatorBase.h"
#include <QtQml/qqmlregistration.h>

namespace md3e {

class ContainedLoadingIndicator : public LoadingIndicatorBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit ContainedLoadingIndicator(QQuickItem *parent = nullptr);
};

} // namespace md3e
