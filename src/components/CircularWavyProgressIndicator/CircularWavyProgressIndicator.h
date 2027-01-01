#pragma once

#include "../LinearProgressIndicator/ProgressIndicatorBase.h"

namespace md3e {

class CircularWavyProgressIndicator : public ProgressIndicatorBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit CircularWavyProgressIndicator(QQuickItem *parent = nullptr);
};

} // namespace md3e
