pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    readonly property color primaryContainerColor: Appearance.tabs.containerColor
    readonly property color secondaryContainerColor: Appearance.tabs.containerColor
    readonly property color primaryContentColor: Appearance.tabs.primaryContentColor
    readonly property color secondaryContentColor: Appearance.tabs.secondaryContentColor
    readonly property real scrollableTabRowEdgeStartPadding: Appearance.tabs.edgePadding
    readonly property real scrollableTabRowMinTabWidth: Appearance.tabs.minTabWidth

    component PrimaryIndicator: Rectangle {
        property real shape: Appearance.tabs.primaryIndicatorRadius
        implicitWidth: Appearance.tabs.minIndicatorWidth
        implicitHeight: Appearance.tabs.primaryIndicatorHeight
        color: Appearance.tabs.indicatorColor
        topLeftRadius: shape
        topRightRadius: shape
        bottomLeftRadius: 0
        bottomRightRadius: 0
        antialiasing: true
    }

    component SecondaryIndicator: Rectangle {
        implicitHeight: Appearance.tabs.secondaryIndicatorHeight
        color: Appearance.tabs.indicatorColor
    }

    readonly property Component primaryIndicator: Component { PrimaryIndicator {} }
    readonly property Component secondaryIndicator: Component { SecondaryIndicator {} }
}
