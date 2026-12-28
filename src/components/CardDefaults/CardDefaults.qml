pragma Singleton
import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root

    readonly property real shape: Appearance.card.radius
    readonly property real elevatedShape: Appearance.card.radius
    readonly property real outlinedShape: Appearance.card.radius

    readonly property Component _colorsFactory: Component { CardColors {} }
    readonly property Component _elevationFactory: Component { CardElevation {} }

    function cardColors(overrides = {}) {
        return _colorsFactory.createObject(null, Object.assign({
            containerColor: Theme.colors.surfaceContainerHighest,
            contentColor: Theme.colors.onSurface,
            disabledContainerColor: Qt.tint(Theme.colors.surfaceContainerHighest,
                ColorScheme.applyAlpha(Theme.colors.surfaceContainerHighest, Appearance.card.disabledContainerOpacity)),
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.card.disabledContentOpacity)
        }, overrides));
    }
    function elevatedCardColors(overrides = {}) {
        return _colorsFactory.createObject(null, Object.assign({
            containerColor: Theme.colors.surfaceContainerLow,
            contentColor: Theme.colors.onSurface,
            disabledContainerColor: Theme.colors.surface,
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.card.disabledContentOpacity)
        }, overrides));
    }
    function outlinedCardColors(overrides = {}) {
        return _colorsFactory.createObject(null, Object.assign({
            containerColor: Theme.colors.surface,
            contentColor: Theme.colors.onSurface,
            disabledContainerColor: Theme.colors.surface,
            disabledContentColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.card.disabledContentOpacity)
        }, overrides));
    }

    function cardElevation(overrides = {}) {
        return _elevationFactory.createObject(null, Object.assign({
            defaultElevation: 0, pressedElevation: 0, focusedElevation: 0, hoveredElevation: 1, draggedElevation: 6, disabledElevation: 0
        }, overrides));
    }
    function elevatedCardElevation(overrides = {}) {
        return _elevationFactory.createObject(null, Object.assign({
            defaultElevation: 1, pressedElevation: 1, focusedElevation: 1, hoveredElevation: 3, draggedElevation: 8, disabledElevation: 1
        }, overrides));
    }
    function outlinedCardElevation(overrides = {}) {
        return _elevationFactory.createObject(null, Object.assign({
            defaultElevation: 0, pressedElevation: 0, focusedElevation: 0, hoveredElevation: 0, draggedElevation: 6, disabledElevation: 0
        }, overrides));
    }

    function outlinedCardBorder(enabled = true) {
        return {
            width: Appearance.card.outlineWidth,
            color: enabled ? Theme.colors.outlineVariant
                : Qt.tint(Theme.colors.surfaceContainerLow,
                    ColorScheme.applyAlpha(Theme.colors.outline, Appearance.card.disabledOutlineOpacity))
        };
    }
}
