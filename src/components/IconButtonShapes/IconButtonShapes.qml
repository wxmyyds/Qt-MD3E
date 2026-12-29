import QtQuick
import MD3E.Theme

QtObject {
    id: root
    property var shape: Appearance.shapes.full
    property var pressedShape: Appearance.shapes.full

    function copy(overrides = {}) {
        return IconButtonDefaults.shapes(Object.assign({
            shape: root.shape,
            pressedShape: root.pressedShape
        }, overrides));
    }
}
