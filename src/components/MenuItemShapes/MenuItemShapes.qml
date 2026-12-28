import QtQuick
import MD3E.Theme

QtObject {
    id: root
    property var shape: Appearance.menu.innerRadius
    property var selectedShape: Appearance.menu.itemRadius

    function resolve(selected) {
        return selected ? selectedShape : shape;
    }

    function copy(overrides = {}) {
        return MenuDefaults.itemShapes(Object.assign({
            shape: root.shape,
            selectedShape: root.selectedShape
        }, overrides));
    }
}
