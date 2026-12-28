import QtQuick
import MD3E.Theme

QtObject {
    id: root
    property var shape: Appearance.chip.radius
    property var selectedShape: Appearance.shapes.full
    property var pressedShape: Appearance.chip.pressedRadius

    function resolve(selected, pressed) {
        if (pressed) return pressedShape;
        if (selected) return selectedShape;
        return shape;
    }

    function copy(overrides = {}) {
        return FilterChipDefaults.shapes(Object.assign({
            shape: root.shape,
            selectedShape: root.selectedShape,
            pressedShape: root.pressedShape
        }, overrides));
    }
}
