pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    id: root

    readonly property real minSmallItemSize: Appearance.carousel.minimumSmallWidth
    readonly property real maxSmallItemSize: Appearance.carousel.maximumSmallWidth
    readonly property real itemSpacing: Appearance.carousel.spacing
    readonly property var contentPadding: ({ start: 0, top: 0, end: 0, bottom: 0 })

    readonly property string singleAdvanceFlingBehavior: "singleAdvance"
    readonly property string multiBrowseFlingBehavior: "multiBrowse"
    readonly property string noSnapFlingBehavior: "noSnap"
}
