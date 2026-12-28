pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    readonly property color containerColor: Appearance.badge.containerColor
    readonly property real size: Appearance.badge.dotSize
    readonly property real largeSize: Appearance.badge.height
}
