import QtQuick
import MD3E.Theme

QtObject {
    id: root
    property var shape: Appearance.menu.groupRadius
    property var inactiveShape: Appearance.shapes.small

    function copy(overrides = {}) {
        return MenuDefaults.groupShapes(Object.assign({
            shape: root.shape,
            inactiveShape: root.inactiveShape
        }, overrides));
    }
}
