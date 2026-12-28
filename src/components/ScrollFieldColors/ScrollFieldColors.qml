import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root
    property color containerColor: Appearance.scrollField.containerColor
    property color contentColor: Appearance.scrollField.contentColor
    property color selectedContentColor: Appearance.scrollField.selectedContentColor
    property color disabledContainerColor: ColorScheme.applyAlpha(Appearance.scrollField.containerColor,
        Appearance.scrollField.disabledOpacity)
    property color disabledContentColor: ColorScheme.applyAlpha(Appearance.scrollField.disabledColor,
        Appearance.scrollField.disabledOpacity)
    property color disabledSelectedContentColor: ColorScheme.applyAlpha(Appearance.scrollField.disabledColor,
        Appearance.scrollField.disabledOpacity)

    function copy(overrides = {}) {
        return ScrollFieldDefaults.colors(Object.assign({
            containerColor: root.containerColor,
            contentColor: root.contentColor,
            selectedContentColor: root.selectedContentColor,
            disabledContainerColor: root.disabledContainerColor,
            disabledContentColor: root.disabledContentColor,
            disabledSelectedContentColor: root.disabledSelectedContentColor
        }, overrides));
    }
}
