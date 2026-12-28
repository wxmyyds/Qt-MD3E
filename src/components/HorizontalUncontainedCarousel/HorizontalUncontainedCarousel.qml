import QtQuick

CarouselBase {
    required property real itemWidth
    _preferredWidth: itemWidth
    _mode: "uncontained"
    flingBehavior: CarouselDefaults.noSnapFlingBehavior
}
