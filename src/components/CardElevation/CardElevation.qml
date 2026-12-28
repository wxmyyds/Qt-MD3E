import QtQuick

QtObject {
    id: root
    property real defaultElevation: 0
    property real pressedElevation: 0
    property real focusedElevation: 0
    property real hoveredElevation: 1
    property real draggedElevation: 6
    property real disabledElevation: 0

    function resolve(interactive, enabled, hovered, focused, pressed, dragged) {
        if (!enabled) return disabledElevation;
        if (!interactive) return defaultElevation;
        if (dragged) return draggedElevation;
        if (pressed) return pressedElevation;
        if (focused) return focusedElevation;
        if (hovered) return hoveredElevation;
        return defaultElevation;
    }

    function copy(overrides = {}) {
        return CardDefaults.cardElevation(Object.assign({
            defaultElevation: root.defaultElevation,
            pressedElevation: root.pressedElevation,
            focusedElevation: root.focusedElevation,
            hoveredElevation: root.hoveredElevation,
            draggedElevation: root.draggedElevation,
            disabledElevation: root.disabledElevation
        }, overrides));
    }
}
