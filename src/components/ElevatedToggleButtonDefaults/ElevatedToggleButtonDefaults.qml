pragma Singleton
import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    readonly property real size: ToggleButtonDefaults.size
    function shapesFor(buttonSize = size) { return ToggleButtonDefaults.shapesFor(buttonSize); }
    function squareShapesFor(buttonSize = size) { return ToggleButtonDefaults.squareShapesFor(buttonSize); }
    function contentPaddingFor(buttonSize = size, hasStartIcon = false, hasEndIcon = false) {
        return ToggleButtonDefaults.contentPaddingFor(buttonSize, hasStartIcon, hasEndIcon);
    }
    function colors(overrides = {}) {
        return ToggleButtonDefaults.colors(Object.assign({
            containerColor: Theme.colors.surfaceContainerLow,
            contentColor: Theme.colors.primary,
            disabledContainerColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.button.disabledContainerOpacity),
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurfaceVariant, Appearance.button.disabledContentOpacity),
            checkedContainerColor: Theme.colors.primary,
            checkedContentColor: Theme.colors.onPrimary
        }, overrides));
    }
    function elevation(overrides = {}) {
        return ToggleButtonDefaults.elevation(Object.assign({
            defaultElevation: 1, pressedElevation: 1, focusedElevation: 1, hoveredElevation: 3
        }, overrides));
    }
}
