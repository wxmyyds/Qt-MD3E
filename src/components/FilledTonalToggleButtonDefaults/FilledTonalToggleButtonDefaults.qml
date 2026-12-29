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
            containerColor: Theme.colors.secondaryContainer,
            contentColor: Theme.colors.onSecondaryContainer,
            disabledContainerColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.button.tonalDisabledContainerOpacity),
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurfaceVariant, Appearance.button.disabledContentOpacity),
            checkedContainerColor: Theme.colors.secondary,
            checkedContentColor: Theme.colors.onSecondary
        }, overrides));
    }
    function elevation(overrides = {}) {
        return ToggleButtonDefaults.elevation(overrides);
    }
}
