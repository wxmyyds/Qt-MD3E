import QtQuick
import MD3E.Theme

QtObject {
    id: root
    property var shape: Appearance.shapes.full
    property var pressedShape: Appearance.button.sizes.small.pressed

    function copy(overrides = {}) {
        return ButtonDefaults.shapes(Object.assign({
            shape: root.shape,
            pressedShape: root.pressedShape
        }, overrides));
    }
}
