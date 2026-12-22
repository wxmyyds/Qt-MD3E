import QtQuick
import MD3E.Theme

SearchOverlay {
    property real collapsedShape: Appearance.search.barHeight / 2
    property rect windowInsets: Qt.rect(0, 0, 0, 0)
    _full: true
    _shape: collapsedShape
    _insets: windowInsets
    colors.containerColor: Appearance.search.fullScreenColor
}
