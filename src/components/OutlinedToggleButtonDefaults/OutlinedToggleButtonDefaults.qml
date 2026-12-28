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
            containerColor: "transparent",
            contentColor: Theme.colors.onSurfaceVariant,
            disabledContainerColor: "transparent",
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurfaceVariant, Appearance.button.disabledContentOpacity),
            checkedContainerColor: Theme.colors.inverseSurface,
            checkedContentColor: Theme.colors.inverseOnSurface
        }, overrides));
    }
    function border(enabled = true, checked = false, buttonSize = size) {
        if (checked) return null;
        return ButtonDefaults.outlinedButtonBorder(enabled, buttonSize);
    }
}
