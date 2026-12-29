import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root
    property color containerColor: Theme.colors.surfaceContainerHighest
    property color contentColor: Theme.colors.onSurface
    property color disabledContainerColor: Qt.tint(Theme.colors.surfaceContainerHighest,
        ColorScheme.applyAlpha(Theme.colors.surfaceContainerHighest, Appearance.card.disabledContainerOpacity))
    property color disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.card.disabledContentOpacity)

    function copy(overrides = {}) {
        return CardDefaults.cardColors(Object.assign({
            containerColor: root.containerColor,
            contentColor: root.contentColor,
            disabledContainerColor: root.disabledContainerColor,
            disabledContentColor: root.disabledContentColor
        }, overrides));
    }
}
