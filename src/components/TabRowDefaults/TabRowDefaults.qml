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

    readonly property Component primaryIndicator: Component {
        Rectangle {
            implicitWidth: Appearance.tabs.minIndicatorWidth
            implicitHeight: Appearance.tabs.primaryIndicatorHeight
            color: Appearance.tabs.indicatorColor
            topLeftRadius: Appearance.tabs.primaryIndicatorRadius
            topRightRadius: topLeftRadius
            antialiasing: true
        }
    }
    readonly property Component secondaryIndicator: Component {
        Rectangle {
            implicitHeight: Appearance.tabs.secondaryIndicatorHeight
            color: Appearance.tabs.indicatorColor
        }
    }
}
