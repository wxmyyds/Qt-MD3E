import QtQuick
import MD3E.Theme

QtObject {
    id: root
    property var shape: Appearance.shapes.full
    property var pressedShape: null
    property var checkedShape: null

    function copy(overrides = {}) {
        return SplitButtonDefaults.shapes(Object.assign({
            shape: root.shape,
            pressedShape: root.pressedShape,
            checkedShape: root.checkedShape
        }, overrides));
    }
}
