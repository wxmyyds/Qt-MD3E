#pragma once

#include "../TopAppBar/TitleAppBar.h"

namespace md3e {

class CenterAlignedTopAppBar : public TitleAppBar {
    Q_OBJECT
    QML_ELEMENT

  public:
    explicit CenterAlignedTopAppBar(QQuickItem *parent = nullptr);
};

} // namespace md3e
