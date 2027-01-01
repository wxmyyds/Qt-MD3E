#pragma once

#include "CarouselBase.h"

namespace md3e {

class HorizontalMultiBrowseCarousel : public CarouselBase {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal preferredItemWidth READ preferredItemWidth WRITE setPreferredItemWidth NOTIFY preferredItemWidthChanged REQUIRED FINAL)
    Q_PROPERTY(qreal minSmallItemWidth READ minSmallItemWidth WRITE setMinSmallItemWidth RESET resetMinSmallItemWidth NOTIFY minSmallItemWidthChanged FINAL)
    Q_PROPERTY(qreal maxSmallItemWidth READ maxSmallItemWidth WRITE setMaxSmallItemWidth RESET resetMaxSmallItemWidth NOTIFY maxSmallItemWidthChanged FINAL)

  public:
    explicit HorizontalMultiBrowseCarousel(QQuickItem *parent = nullptr)
        : CarouselBase(MultiBrowse, parent) {}
};

} // namespace md3e
