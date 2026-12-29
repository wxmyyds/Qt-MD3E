pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    readonly property real shape: Appearance.dialog.radius
    readonly property color containerColor: Theme.colors.surfaceContainerHigh
    readonly property color iconContentColor: Theme.colors.secondary
    readonly property color titleContentColor: Theme.colors.onSurface
    readonly property color textContentColor: Theme.colors.onSurfaceVariant
    readonly property real tonalElevation: 0
    readonly property real iconSize: Appearance.dialog.iconSize
}
