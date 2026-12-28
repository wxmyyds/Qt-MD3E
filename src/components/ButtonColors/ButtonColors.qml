import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root
    property color containerColor: Theme.colors.primary
    property color contentColor: Theme.colors.onPrimary
    property color disabledContainerColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.button.disabledContainerOpacity)
    property color disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurfaceVariant, Appearance.button.disabledContentOpacity)

    function copy(overrides = {}) {
        return ButtonDefaults.buttonColors(Object.assign({
            containerColor: root.containerColor,
            contentColor: root.contentColor,
            disabledContainerColor: root.disabledContainerColor,
            disabledContentColor: root.disabledContentColor
        }, overrides));
    }
}
