import QtQuick
import MD3E.Theme
import MD3E.Color

QtObject {
    component DragHandle: Rectangle {
        property real shape: height / 2
        implicitWidth: Appearance.bottomSheet.handleWidth
        implicitHeight: Appearance.bottomSheet.handleHeight
        radius: shape
        color: ColorScheme.applyAlpha(Appearance.bottomSheet.handleColor, Appearance.bottomSheet.handleOpacity)
        Accessible.ignored: true
    }
}
