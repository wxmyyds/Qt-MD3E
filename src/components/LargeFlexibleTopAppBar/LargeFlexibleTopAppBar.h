#pragma once

#include "../TopAppBar/TitleAppBar.h"

namespace md3e {

class LargeFlexibleTopAppBar : public TitleAppBar {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal collapsedHeight READ collapsedHeight WRITE setCollapsedHeight NOTIFY collapsedHeightChanged FINAL)

  public:
    explicit LargeFlexibleTopAppBar(QQuickItem *parent = nullptr);
};

} // namespace md3e
