pragma Singleton
import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    readonly property real hiddenShape: 0
    readonly property real expandedShape: Appearance.bottomSheet.corner
    readonly property color containerColor: Appearance.bottomSheet.containerColor
    readonly property real elevation: Appearance.bottomSheet.tonalElevation
    readonly property color scrimColor: ColorScheme.applyAlpha(Appearance.bottomSheet.scrimColor, Appearance.bottomSheet.scrimOpacity)
    readonly property real sheetPeekHeight: 56
    readonly property real sheetMaxWidth: Appearance.bottomSheet.maxWidth
    readonly property rect standardWindowInsets: Qt.rect(0, 0, 0, 0)
    readonly property rect modalWindowInsets: Qt.rect(0, 0, 0, 0)

    component DragHandle: Rectangle {
        property real shape: height / 2
        implicitWidth: Appearance.bottomSheet.handleWidth
        implicitHeight: Appearance.bottomSheet.handleHeight
        radius: shape
        color: ColorScheme.applyAlpha(Appearance.bottomSheet.handleColor, 0.4)
        Accessible.ignored: true
    }
}
