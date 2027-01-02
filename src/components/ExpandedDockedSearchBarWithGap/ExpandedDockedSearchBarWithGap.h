#pragma once

#include "../SearchBar/SearchOverlay.h"

namespace md3e {

class ExpandedDockedSearchBarWithGap : public SearchOverlay {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal shape READ shape WRITE setShape RESET resetShape NOTIFY shapeChanged FINAL)
    Q_PROPERTY(qreal dropdownShape READ dropdownShape WRITE setDropdownShape RESET resetDropdownShape NOTIFY dropdownShapeChanged FINAL)
    Q_PROPERTY(qreal dropdownGapSize READ dropdownGapSize WRITE setDropdownGapSize RESET resetDropdownGapSize NOTIFY dropdownGapSizeChanged FINAL)
    Q_PROPERTY(QColor dropdownScrimColor READ dropdownScrimColor WRITE setDropdownScrimColor RESET resetDropdownScrimColor NOTIFY dropdownScrimColorChanged FINAL)

  public:
    explicit ExpandedDockedSearchBarWithGap(QQuickItem *parent = nullptr)
        : SearchOverlay(WithGap, parent) {}
};

} // namespace md3e
