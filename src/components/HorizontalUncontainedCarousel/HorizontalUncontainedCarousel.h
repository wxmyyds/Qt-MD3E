#pragma once

#include "../HorizontalMultiBrowseCarousel/CarouselBase.h"

namespace md3e {

class HorizontalUncontainedCarousel : public CarouselBase {
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(qreal itemWidth READ preferredItemWidth WRITE setPreferredItemWidth NOTIFY preferredItemWidthChanged REQUIRED FINAL)

  public:
    explicit HorizontalUncontainedCarousel(QQuickItem *parent = nullptr)
        : CarouselBase(Uncontained, parent) {}
};

} // namespace md3e
