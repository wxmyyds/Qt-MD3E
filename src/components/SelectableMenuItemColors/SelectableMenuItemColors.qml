import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root
    readonly property color _disabledInk: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.menu.disabledOpacity)
    readonly property color _disabledFill: ColorScheme.applyAlpha(Theme.colors.onSurface, 0.12)

    property color containerColor: "transparent"
    property color textColor: Theme.colors.onSurface
    property color leadingIconColor: Theme.colors.onSurfaceVariant
    property color trailingContentColor: Theme.colors.onSurfaceVariant
    property color disabledContainerColor: "transparent"
    property color disabledTextColor: _disabledInk
    property color disabledLeadingIconColor: _disabledInk
    property color disabledTrailingContentColor: _disabledInk
    property color selectedContainerColor: Theme.colors.tertiaryContainer
    property color selectedTextColor: Theme.colors.onTertiaryContainer
    property color selectedLeadingIconColor: Theme.colors.onTertiaryContainer
    property color selectedTrailingContentColor: Theme.colors.onTertiaryContainer

    function resolveContainer(enabled, selected) {
        if (!enabled) return selected ? _disabledFill : disabledContainerColor;
        return selected ? selectedContainerColor : containerColor;
    }
    function resolveText(enabled, selected) {
        if (!enabled) return disabledTextColor;
        return selected ? selectedTextColor : textColor;
    }
    function resolveLeading(enabled, selected) {
        if (!enabled) return disabledLeadingIconColor;
        return selected ? selectedLeadingIconColor : leadingIconColor;
    }
    function resolveTrailing(enabled, selected) {
        if (!enabled) return disabledTrailingContentColor;
        return selected ? selectedTrailingContentColor : trailingContentColor;
    }

    function copy(overrides = {}) {
        const fields = [
            "containerColor", "textColor", "leadingIconColor", "trailingContentColor",
            "disabledContainerColor", "disabledTextColor", "disabledLeadingIconColor", "disabledTrailingContentColor",
            "selectedContainerColor", "selectedTextColor", "selectedLeadingIconColor", "selectedTrailingContentColor"
        ];
        const base = {};
        for (const f of fields) base[f] = root[f];
        return MenuDefaults.selectableItemColors(Object.assign(base, overrides));
    }
}
