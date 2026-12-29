import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root
    readonly property color _disabledInk: ColorScheme.applyAlpha(Theme.colors.onSurfaceVariant, 0.38)

    property color selectedIconColor: Theme.colors.onSecondaryContainer
    property color selectedTextColor: Theme.colors.secondary
    property color selectedTextColorStartIconPosition: Theme.colors.onSecondaryContainer
    property color selectedIndicatorColor: Theme.colors.secondaryContainer
    property color unselectedIconColor: Theme.colors.onSurfaceVariant
    property color unselectedTextColor: Theme.colors.onSurfaceVariant
    property color disabledIconColor: _disabledInk
    property color disabledTextColor: _disabledInk

    function resolveIcon(enabled, selected) {
        if (!enabled) return disabledIconColor;
        return selected ? selectedIconColor : unselectedIconColor;
    }

    function resolveText(enabled, selected, startPosition = false) {
        if (!enabled) return disabledTextColor;
        if (selected) return startPosition ? selectedTextColorStartIconPosition : selectedTextColor;
        return unselectedTextColor;
    }

    function copy(overrides = {}) {
        const fields = [
            "selectedIconColor", "selectedTextColor", "selectedTextColorStartIconPosition",
            "selectedIndicatorColor", "unselectedIconColor", "unselectedTextColor",
            "disabledIconColor", "disabledTextColor"
        ];
        const base = {};
        for (const f of fields) base[f] = root[f];
        return ShortNavigationBarItemDefaults.colors(Object.assign(base, overrides));
    }
}
