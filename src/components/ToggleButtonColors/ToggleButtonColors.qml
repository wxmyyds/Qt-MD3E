import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root
    property color containerColor: Theme.colors.surfaceContainer
    property color contentColor: Theme.colors.onSurfaceVariant
    property color disabledContainerColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.button.disabledContainerOpacity)
    property color disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurfaceVariant, Appearance.button.disabledContentOpacity)
    property color checkedContainerColor: Theme.colors.primary
    property color checkedContentColor: Theme.colors.onPrimary

    function copy(overrides = {}) {
        return ToggleButtonDefaults.colors(Object.assign({
            containerColor: root.containerColor,
            contentColor: root.contentColor,
            disabledContainerColor: root.disabledContainerColor,
            disabledContentColor: root.disabledContentColor,
            checkedContainerColor: root.checkedContainerColor,
            checkedContentColor: root.checkedContentColor
        }, overrides));
    }
}
