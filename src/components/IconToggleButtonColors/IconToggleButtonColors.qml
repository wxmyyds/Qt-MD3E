import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root
    property color containerColor: "transparent"
    property color contentColor: Theme.colors.onSurfaceVariant
    property color disabledContainerColor: "transparent"
    property color disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.iconButton.disabledContentOpacity)
    property color checkedContainerColor: "transparent"
    property color checkedContentColor: Theme.colors.primary
    property bool _followToolbarColors: false

    function copy(overrides = {}) {
        return IconButtonDefaults.iconToggleButtonColors(Object.assign({
            containerColor: root.containerColor,
            contentColor: root.contentColor,
            disabledContainerColor: root.disabledContainerColor,
            disabledContentColor: root.disabledContentColor,
            checkedContainerColor: root.checkedContainerColor,
            checkedContentColor: root.checkedContentColor,
            _followToolbarColors: false
        }, overrides));
    }
}
