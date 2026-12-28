import QtQuick
import MD3E.Theme

QtObject {
    id: root
    property color containerColor: Theme.colors.surfaceContainerHighest
    property color contentColor: Theme.colors.onSurface
    property color periodSelectorBorderColor: Theme.colors.outline
    property color periodSelectorSelectedContainerColor: Theme.colors.tertiaryContainer
    property color periodSelectorUnselectedContainerColor: "transparent"
    property color periodSelectorSelectedContentColor: Theme.colors.onTertiaryContainer
    property color periodSelectorUnselectedContentColor: Theme.colors.onSurfaceVariant

    function copy(overrides = {}) {
        return TimeInputDefaults.colors(Object.assign({
            containerColor: root.containerColor,
            contentColor: root.contentColor,
            periodSelectorBorderColor: root.periodSelectorBorderColor,
            periodSelectorSelectedContainerColor: root.periodSelectorSelectedContainerColor,
            periodSelectorUnselectedContainerColor: root.periodSelectorUnselectedContainerColor,
            periodSelectorSelectedContentColor: root.periodSelectorSelectedContentColor,
            periodSelectorUnselectedContentColor: root.periodSelectorUnselectedContentColor
        }, overrides));
    }
}
