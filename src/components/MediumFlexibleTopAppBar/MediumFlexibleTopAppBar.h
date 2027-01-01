#pragma once

#include "../TopAppBar/TitleAppBar.h"

namespace md3e {

class MediumFlexibleTopAppBar : public TitleAppBar {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal collapsedHeight READ collapsedHeight WRITE setCollapsedHeight NOTIFY collapsedHeightChanged FINAL)

  public:
    explicit MediumFlexibleTopAppBar(QQuickItem *parent = nullptr);
};

} // namespace md3e
