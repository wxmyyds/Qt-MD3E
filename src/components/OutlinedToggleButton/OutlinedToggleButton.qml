import QtQuick

ToggleButtonBase {
    shapes: OutlinedToggleButtonDefaults.shapesFor(buttonSize)
    colors: OutlinedToggleButtonDefaults.colors()
    elevation: null
    border: OutlinedToggleButtonDefaults.border(enabled, checked, buttonSize)
}
