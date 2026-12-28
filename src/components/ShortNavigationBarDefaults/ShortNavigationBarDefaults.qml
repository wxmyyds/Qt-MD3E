pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    readonly property color containerColor: Theme.colors.surfaceContainer
    readonly property color contentColor: Theme.colors.onSurfaceVariant
    readonly property int arrangement: ShortNavigationBarArrangement.EqualWeight
    readonly property rect windowInsets: Qt.rect(0, 0, 0, 0)
}
