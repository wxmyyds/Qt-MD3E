import QtQuick

QtObject {
    id: root
    property real defaultElevation: 0
    property real pressedElevation: 0
    property real focusedElevation: 0
    property real hoveredElevation: 1
    property real disabledElevation: 0

    function resolve(enabled, hovered, focused, pressed) {
        if (!enabled) return disabledElevation;
        if (pressed) return pressedElevation;
        if (focused) return focusedElevation;
        if (hovered) return hoveredElevation;
        return defaultElevation;
    }

    function copy(overrides = {}) {
        return ButtonDefaults.buttonElevation(Object.assign({
            defaultElevation: root.defaultElevation,
            pressedElevation: root.pressedElevation,
            focusedElevation: root.focusedElevation,
            hoveredElevation: root.hoveredElevation,
            disabledElevation: root.disabledElevation
        }, overrides));
    }
}
