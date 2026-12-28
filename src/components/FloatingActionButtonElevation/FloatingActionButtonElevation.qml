import QtQuick

QtObject {
    id: root
    property real defaultElevation: 6
    property real pressedElevation: 6
    property real focusedElevation: 6
    property real hoveredElevation: 8

    function resolve(hovered, focused, pressed) {
        if (pressed) return pressedElevation;
        if (focused) return focusedElevation;
        if (hovered) return hoveredElevation;
        return defaultElevation;
    }

    function copy(overrides = {}) {
        return FloatingActionButtonDefaults.elevation(Object.assign({
            defaultElevation: root.defaultElevation,
            pressedElevation: root.pressedElevation,
            focusedElevation: root.focusedElevation,
            hoveredElevation: root.hoveredElevation
        }, overrides));
    }
}
