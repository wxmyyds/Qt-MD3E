#pragma once

#include "../HorizontalMultiBrowseCarousel/CarouselBase.h"

namespace md3e {

class HorizontalCenteredHeroCarousel : public CarouselBase {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal preferredItemWidth READ preferredItemWidth WRITE setPreferredItemWidth NOTIFY preferredItemWidthChanged FINAL)
    Q_PROPERTY(qreal minSmallItemWidth READ minSmallItemWidth WRITE setMinSmallItemWidth RESET resetMinSmallItemWidth NOTIFY minSmallItemWidthChanged FINAL)
    Q_PROPERTY(qreal maxSmallItemWidth READ maxSmallItemWidth WRITE setMaxSmallItemWidth RESET resetMaxSmallItemWidth NOTIFY maxSmallItemWidthChanged FINAL)

  public:
    explicit HorizontalCenteredHeroCarousel(QQuickItem *parent = nullptr)
        : CarouselBase(CenteredHero, parent) {}
};

} // namespace md3e
