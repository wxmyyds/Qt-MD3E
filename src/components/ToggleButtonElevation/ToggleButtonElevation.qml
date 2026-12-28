import QtQuick

// Same state precedence as an action button, with a distinct toggle API type.
ButtonElevation {
    function copy(overrides = {}) {
        return ToggleButtonDefaults.elevation(Object.assign({
            defaultElevation, pressedElevation, focusedElevation, hoveredElevation, disabledElevation
        }, overrides));
    }
}
