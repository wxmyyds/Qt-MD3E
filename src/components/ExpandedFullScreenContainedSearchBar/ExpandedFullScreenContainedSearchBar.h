#pragma once

#include "../SearchBar/SearchOverlay.h"

namespace md3e {

class ExpandedFullScreenContainedSearchBar : public SearchOverlay {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal collapsedShape READ shape WRITE setShape RESET resetShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(QRectF windowInsets READ windowInsets WRITE setWindowInsets NOTIFY windowInsetsChanged FINAL)

  public:
    explicit ExpandedFullScreenContainedSearchBar(QQuickItem *parent = nullptr)
        : SearchOverlay(Contained, parent) {}
};

} // namespace md3e
