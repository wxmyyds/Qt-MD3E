import QtQuick
import MD3E.Theme

QtObject {
    id: root
    property real elevation: 0
    property real pressedElevation: 0
    property real focusedElevation: 0
    property real hoveredElevation: 0
    property real draggedElevation: Appearance.chip.draggedElevation
    property real disabledElevation: 0

    function resolve(enabled, hovered, focused, pressed, dragged) {
        if (!enabled) return disabledElevation;
        if (dragged) return draggedElevation;
        if (pressed) return pressedElevation;
        if (focused) return focusedElevation;
        if (hovered) return hoveredElevation;
        return elevation;
    }

    function copy(overrides = {}) {
        return FilterChipDefaults.filterChipElevation(Object.assign({
            elevation: root.elevation,
            pressedElevation: root.pressedElevation,
            focusedElevation: root.focusedElevation,
            hoveredElevation: root.hoveredElevation,
            draggedElevation: root.draggedElevation,
            disabledElevation: root.disabledElevation
        }, overrides));
    }
}
