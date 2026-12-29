import QtQuick
import MD3E.Theme

QtObject {
    id: root
    property color containerColor: Theme.colors.surfaceContainer
    property color contentColor: Theme.colors.onSurfaceVariant
    property color titleContentColor: Theme.colors.onSurfaceVariant
    property color actionContentColor: Theme.colors.primary

    function copy(overrides = {}) {
        return TooltipDefaults.richTooltipColors(Object.assign({
            containerColor: root.containerColor,
            contentColor: root.contentColor,
            titleContentColor: root.titleContentColor,
            actionContentColor: root.actionContentColor
        }, overrides));
    }
}
