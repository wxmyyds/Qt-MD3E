#pragma once

#include "../LinearProgressIndicator/ProgressIndicatorBase.h"

namespace md3e {

class CircularProgressIndicator : public ProgressIndicatorBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit CircularProgressIndicator(QQuickItem *parent = nullptr);
};

} // namespace md3e
