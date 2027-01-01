#pragma once

#include "../HorizontalDivider/DividerLine.h"

namespace md3e {

class HorizontalDivider : public DividerLine {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit HorizontalDivider(QQuickItem *parent = nullptr);
};

} // namespace md3e
