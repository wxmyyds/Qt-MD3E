#pragma once

#include "TitleAppBar.h"

namespace md3e {

class TopAppBar : public TitleAppBar {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit TopAppBar(QQuickItem *parent = nullptr);
};

} // namespace md3e
