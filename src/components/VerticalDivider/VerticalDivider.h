#pragma once

#include "../HorizontalDivider/DividerLine.h"

namespace md3e {

class VerticalDivider : public DividerLine {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit VerticalDivider(QQuickItem *parent = nullptr);
};

} // namespace md3e
