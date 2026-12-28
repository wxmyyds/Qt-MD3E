import QtQuick
import MD3E.Theme

QtObject {
    id: root

    property var shape: Appearance.list.innerRadius
    property var selectedShape: Appearance.list.outerRadius
    property var pressedShape: Appearance.list.outerRadius
    property var focusedShape: Appearance.list.outerRadius
    property var hoveredShape: Appearance.list.hoverRadius
    property var draggedShape: Appearance.list.outerRadius

    function resolve(interactive, enabled, selected, hovered, focused, pressed, dragged) {
        if (!enabled) return selected ? selectedShape : shape;
        if (!interactive) return shape;
        if (pressed) return pressedShape;
        if (dragged) return draggedShape;
        if (selected) return selectedShape;
        if (focused) return focusedShape;
        if (hovered) return hoveredShape;
        return shape;
    }

    function copy(overrides = {}) {
        return ListItemDefaults.shapes(Object.assign({
            shape: root.shape,
            selectedShape: root.selectedShape,
            pressedShape: root.pressedShape,
            focusedShape: root.focusedShape,
            hoveredShape: root.hoveredShape,
            draggedShape: root.draggedShape
        }, overrides));
    }
}
