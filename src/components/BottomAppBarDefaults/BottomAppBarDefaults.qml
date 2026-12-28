pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    readonly property color containerColor: Appearance.toolbar.standardContainerColor
    readonly property real containerElevation: 0
    readonly property real flexibleBottomAppBarHeight: Appearance.toolbar.containerSize
    readonly property var flexibleContentPadding: ({start: Appearance.toolbar.dockedPadding, top: 0, end: Appearance.toolbar.dockedPadding, bottom: 0})
    readonly property var flexibleHorizontalArrangement: "spaceBetween"
    readonly property var flexibleFixedHorizontalArrangement: ({spacing: Appearance.toolbar.dockedSpacing, alignment: Qt.AlignHCenter})
    readonly property rect windowInsets: Qt.rect(0, 0, 0, 0)
    readonly property QtObject snapAnimationSpec: Appearance.animation.expressiveFastSpatial
    component ExitAlwaysScrollBehavior: BottomAppBarScrollBehavior {}
}
