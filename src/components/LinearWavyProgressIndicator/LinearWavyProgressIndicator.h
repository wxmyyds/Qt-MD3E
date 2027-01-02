#pragma once

#include "../LinearProgressIndicator/ProgressIndicatorBase.h"

namespace md3e {

class LinearWavyProgressIndicator : public ProgressIndicatorBase {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit LinearWavyProgressIndicator(QQuickItem *parent = nullptr);
};

} // namespace md3e
