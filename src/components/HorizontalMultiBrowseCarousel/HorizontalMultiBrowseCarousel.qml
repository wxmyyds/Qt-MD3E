import QtQuick

CarouselBase {
    id: carousel
    required property real preferredItemWidth
    property alias minSmallItemWidth: carousel._minSmallWidth
    property alias maxSmallItemWidth: carousel._maxSmallWidth
    _preferredWidth: preferredItemWidth
    _mode: "multiBrowse"
    flingBehavior: CarouselDefaults.singleAdvanceFlingBehavior
}
