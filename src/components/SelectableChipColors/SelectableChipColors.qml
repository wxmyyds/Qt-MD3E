import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root
    readonly property color _disabledInk: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.chip.disabledContentOpacity)
    readonly property color _disabledFill: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.chip.disabledContainerOpacity)

    property color containerColor: "transparent"
    property color labelColor: Theme.colors.onSurfaceVariant
    property color leadingIconColor: Theme.colors.primary
    property color trailingIconColor: Theme.colors.onSurfaceVariant
    property color disabledContainerColor: "transparent"
    property color disabledLabelColor: _disabledInk
    property color disabledLeadingIconColor: _disabledInk
    property color disabledTrailingIconColor: _disabledInk
    property color selectedContainerColor: Theme.colors.secondaryContainer
    property color disabledSelectedContainerColor: _disabledFill
    property color selectedLabelColor: Theme.colors.onSecondaryContainer
    property color selectedLeadingIconColor: Theme.colors.onSecondaryContainer
    property color selectedTrailingIconColor: Theme.colors.onSecondaryContainer

    function resolveContainer(enabled, selected) {
        if (!enabled) return selected ? disabledSelectedContainerColor : disabledContainerColor;
        return selected ? selectedContainerColor : containerColor;
    }
    function resolveLabel(enabled, selected) {
        if (!enabled) return disabledLabelColor;
        return selected ? selectedLabelColor : labelColor;
    }
    function resolveLeading(enabled, selected) {
        if (!enabled) return disabledLeadingIconColor;
        return selected ? selectedLeadingIconColor : leadingIconColor;
    }
    function resolveTrailing(enabled, selected) {
        if (!enabled) return disabledTrailingIconColor;
        return selected ? selectedTrailingIconColor : trailingIconColor;
    }

    function copy(overrides = {}) {
        const fields = [
            "containerColor", "labelColor", "leadingIconColor", "trailingIconColor",
            "disabledContainerColor", "disabledLabelColor", "disabledLeadingIconColor", "disabledTrailingIconColor",
            "selectedContainerColor", "disabledSelectedContainerColor",
            "selectedLabelColor", "selectedLeadingIconColor", "selectedTrailingIconColor"
        ];
        const base = {};
        for (const f of fields) base[f] = root[f];
        return FilterChipDefaults.filterChipColors(Object.assign(base, overrides));
    }
}
