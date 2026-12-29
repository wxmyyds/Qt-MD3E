import QtQuick

CarouselBase {
    id: carousel
    property real preferredItemWidth: -1
    property alias minSmallItemWidth: carousel._minSmallWidth
    property alias maxSmallItemWidth: carousel._maxSmallWidth
    _preferredWidth: preferredItemWidth
    _mode: "centeredHero"
    flingBehavior: CarouselDefaults.singleAdvanceFlingBehavior
}
