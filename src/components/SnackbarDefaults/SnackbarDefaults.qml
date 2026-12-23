pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    readonly property real shape: Appearance.snackbar.shape
    readonly property color color: Appearance.snackbar.containerColor
    readonly property color contentColor: Appearance.snackbar.contentColor
    readonly property color actionColor: Appearance.snackbar.actionColor
    readonly property color actionContentColor: Appearance.snackbar.actionColor
    readonly property color dismissActionContentColor: Appearance.snackbar.dismissActionContentColor
}
