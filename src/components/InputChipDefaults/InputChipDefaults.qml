pragma Singleton
import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root

    readonly property real height: Appearance.chip.height
    readonly property real iconSize: Appearance.chip.iconSize
    readonly property real avatarSize: Appearance.chip.avatarSize
    readonly property var shape: Appearance.chip.radius
    readonly property real horizontalSpacing: Appearance.chip.horizontalSpacing
    readonly property real compactHorizontalSpacing: Appearance.chip.compactHorizontalSpacing

    function horizontalArrangement(hasAvatar = false, hasLeadingIcon = false, hasTrailingIcon = false) {
        if (typeof hasAvatar === "number") return FilterChipDefaults.horizontalArrangement(hasAvatar);
        return FilterChipDefaults.horizontalArrangement(hasAvatar || hasLeadingIcon, hasTrailingIcon);
    }

    function contentPadding(hasAvatar, hasLeadingIcon, hasTrailingIcon) {
        return { start: hasAvatar || !hasLeadingIcon ? Appearance.chip.avatarPadding : Appearance.chip.iconPadding,
                 end: hasTrailingIcon ? Appearance.chip.iconPadding : Appearance.chip.avatarPadding,
                 top: 0, bottom: 0 };
    }

    function shapes(overrides = {}) {
        return FilterChipDefaults.shapes(overrides);
    }

    function inputChipColors(overrides = {}) {
        return FilterChipDefaults.filterChipColors(Object.assign({
            leadingIconColor: Theme.colors.primary,
            trailingIconColor: Theme.colors.onSurfaceVariant
        }, overrides));
    }

    function tonalInputChipColors() {
        return inputChipColors({ leadingIconColor: Theme.colors.onSurfaceVariant });
    }

    function inputChipElevation(overrides = {}) {
        return FilterChipDefaults.filterChipElevation(Object.assign({
            hoveredElevation: 0
        }, overrides));
    }

    function inputChipBorder(enabled = true, selected = false, borderColor = Theme.colors.outlineVariant, selectedBorderColor = "transparent",
                             disabledBorderColor = undefined, disabledSelectedBorderColor = "transparent",
                             borderWidth = Appearance.chip.outlineWidth, selectedBorderWidth = 0) {
        return FilterChipDefaults.filterChipBorder(
            enabled, selected, borderColor, selectedBorderColor,
            disabledBorderColor, disabledSelectedBorderColor, borderWidth, selectedBorderWidth
        );
    }
}
