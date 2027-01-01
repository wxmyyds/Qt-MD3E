#pragma once

#include "../SearchBar/SearchOverlay.h"

namespace md3e {

class ExpandedFullScreenSearchBar : public SearchOverlay {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal collapsedShape READ shape WRITE setShape RESET resetShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(qreal fullScreenShape READ dropdownShape WRITE setDropdownShape RESET resetDropdownShape NOTIFY dropdownShapeChanged FINAL)
    Q_PROPERTY(QRectF windowInsets READ windowInsets WRITE setWindowInsets NOTIFY windowInsetsChanged FINAL)

  public:
    explicit ExpandedFullScreenSearchBar(QQuickItem *parent = nullptr)
        : SearchOverlay(FullScreen, parent) {}
};

} // namespace md3e
