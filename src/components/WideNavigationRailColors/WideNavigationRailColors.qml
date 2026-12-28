import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root
    property color containerColor: Theme.colors.surface
    property color contentColor: Theme.colors.onSurfaceVariant
    property color modalContainerColor: Theme.colors.surfaceContainer
    property color modalScrimColor: ColorScheme.applyAlpha(Theme.colors.scrim, 0.32)
    property color modalContentColor: Theme.colors.onSurfaceVariant

    function copy(overrides = {}) {
        return WideNavigationRailDefaults.colors(Object.assign({
            containerColor: root.containerColor,
            contentColor: root.contentColor,
            modalContainerColor: root.modalContainerColor,
            modalScrimColor: root.modalScrimColor,
            modalContentColor: root.modalContentColor
        }, overrides));
    }
}
