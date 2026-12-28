import QtQuick
import MD3E.Theme

QtObject {
    id: root
    property var shape: Appearance.shapes.full
    property var pressedShape: Appearance.button.sizes.small.pressed
    property var checkedShape: Appearance.button.sizes.small.square

    function copy(overrides = {}) {
        return ToggleButtonDefaults.shapes(Object.assign({
            shape: root.shape,
            pressedShape: root.pressedShape,
            checkedShape: root.checkedShape
        }, overrides));
    }
}
