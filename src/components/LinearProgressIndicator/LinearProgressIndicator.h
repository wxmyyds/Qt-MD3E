#pragma once

#include "ProgressIndicatorBase.h"

namespace md3e {

class LinearProgressIndicator : public ProgressIndicatorBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit LinearProgressIndicator(QQuickItem *parent = nullptr);
};

} // namespace md3e
