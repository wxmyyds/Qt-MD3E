pragma Singleton
import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root

    readonly property real height: Appearance.chip.height
    readonly property real iconSize: Appearance.chip.iconSize
    readonly property var shape: Appearance.chip.radius
    readonly property real horizontalSpacing: Appearance.chip.horizontalSpacing
    readonly property real compactHorizontalSpacing: Appearance.chip.compactHorizontalSpacing
    readonly property var contentPadding: ({ start: Appearance.chip.iconPadding, end: Appearance.chip.iconPadding, top: 0, bottom: 0 })

    function horizontalArrangement(hasLeadingIcon = false, hasTrailingIcon = false) {
        if (typeof hasLeadingIcon === "number")
            return { leadingSpacing: hasLeadingIcon, trailingSpacing: hasLeadingIcon };
        return { leadingSpacing: hasLeadingIcon ? compactHorizontalSpacing : horizontalSpacing,
                 trailingSpacing: hasTrailingIcon ? compactHorizontalSpacing : horizontalSpacing };
    }

    readonly property Component _shapesFactory: Component { ChipShapes {} }
    readonly property Component _colorsFactory: Component { SelectableChipColors {} }
    readonly property Component _elevationFactory: Component { SelectableChipElevation {} }

    function shapes(overrides = {}) {
        return _shapesFactory.createObject(null, overrides);
    }

    function filterChipColors(overrides = {}) {
        return _colorsFactory.createObject(null, Object.assign({
            containerColor: "transparent",
            labelColor: Theme.colors.onSurfaceVariant,
            leadingIconColor: Theme.colors.primary,
            trailingIconColor: Theme.colors.onSurfaceVariant,
            disabledContainerColor: "transparent",
            selectedContainerColor: Theme.colors.secondaryContainer,
            disabledSelectedContainerColor: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.chip.disabledContainerOpacity),
            selectedLabelColor: Theme.colors.onSecondaryContainer,
            selectedLeadingIconColor: Theme.colors.onSecondaryContainer,
            selectedTrailingIconColor: Theme.colors.onSecondaryContainer
        }, overrides));
    }

    function elevatedFilterChipColors(overrides = {}) {
        const disabledFill = ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.chip.disabledContainerOpacity);
        return _colorsFactory.createObject(null, Object.assign({
            containerColor: Theme.colors.surfaceContainerLow,
            labelColor: Theme.colors.onSurfaceVariant,
            leadingIconColor: Theme.colors.primary,
            trailingIconColor: Theme.colors.onSurfaceVariant,
            disabledContainerColor: disabledFill,
            selectedContainerColor: Theme.colors.secondaryContainer,
            disabledSelectedContainerColor: disabledFill,
            selectedLabelColor: Theme.colors.onSecondaryContainer,
            selectedLeadingIconColor: Theme.colors.onSecondaryContainer,
            selectedTrailingIconColor: Theme.colors.onSecondaryContainer
        }, overrides));
    }

    function tonalFilterChipColors() {
        return filterChipColors({ leadingIconColor: Theme.colors.onSurfaceVariant });
    }

    function tonalElevatedFilterChipColors() {
        return elevatedFilterChipColors({ leadingIconColor: Theme.colors.onSurfaceVariant });
    }

    function filterChipElevation(overrides = {}) {
        return _elevationFactory.createObject(null, Object.assign({
            elevation: 0,
            pressedElevation: 0,
            focusedElevation: 0,
            hoveredElevation: Appearance.chip.restingElevation,
            draggedElevation: Appearance.chip.draggedElevation,
            disabledElevation: 0
        }, overrides));
    }

    function elevatedFilterChipElevation(overrides = {}) {
        return _elevationFactory.createObject(null, Object.assign({
            elevation: Appearance.chip.restingElevation,
            pressedElevation: Appearance.chip.restingElevation,
            focusedElevation: Appearance.chip.restingElevation,
            hoveredElevation: Appearance.chip.hoveredElevation,
            draggedElevation: Appearance.chip.draggedElevation,
            disabledElevation: 0
        }, overrides));
    }

    function filterChipBorder(enabled = true, selected = false, borderColor = Theme.colors.outlineVariant, selectedBorderColor = "transparent",
                              disabledBorderColor = undefined, disabledSelectedBorderColor = "transparent",
                              borderWidth = Appearance.chip.outlineWidth, selectedBorderWidth = 0) {
        const disColor = disabledBorderColor !== undefined ? disabledBorderColor
            : ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.chip.disabledContainerOpacity);
        const w = selected ? selectedBorderWidth : borderWidth;
        const c = enabled ? (selected ? selectedBorderColor : borderColor)
            : (selected ? disabledSelectedBorderColor : disColor);
        return { width: w, color: c };
    }
}
