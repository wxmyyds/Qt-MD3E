import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root

    readonly property color _disabledInk: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.list.disabledOpacity)

    property color containerColor: Appearance.list.containerColor
    property color contentColor: Appearance.list.labelColor
    property color leadingContentColor: Appearance.list.supportingColor
    property color trailingContentColor: Appearance.list.supportingColor
    property color overlineContentColor: Appearance.list.supportingColor
    property color supportingContentColor: Appearance.list.supportingColor

    property color disabledContainerColor: Appearance.list.containerColor
    property color disabledContentColor: _disabledInk
    property color disabledLeadingContentColor: _disabledInk
    property color disabledTrailingContentColor: _disabledInk
    property color disabledOverlineContentColor: _disabledInk
    property color disabledSupportingContentColor: _disabledInk

    property color selectedContainerColor: Appearance.list.selectedColor
    property color selectedContentColor: Appearance.list.selectedContentColor
    property color selectedLeadingContentColor: Appearance.list.selectedContentColor
    property color selectedTrailingContentColor: Appearance.list.selectedContentColor
    property color selectedOverlineContentColor: Appearance.list.selectedContentColor
    property color selectedSupportingContentColor: Appearance.list.selectedContentColor

    property color draggedContainerColor: Theme.colors.tertiaryContainer
    property color draggedContentColor: Theme.colors.onTertiaryContainer
    property color draggedLeadingContentColor: Theme.colors.onTertiaryContainer
    property color draggedTrailingContentColor: Theme.colors.onTertiaryContainer
    property color draggedOverlineContentColor: Theme.colors.onTertiaryContainer
    property color draggedSupportingContentColor: Theme.colors.onTertiaryContainer

    function resolveContainer(enabled, selected, dragged) {
        if (!enabled) return disabledContainerColor;
        if (dragged) return draggedContainerColor;
        if (selected) return selectedContainerColor;
        return containerColor;
    }

    function resolveRole(role, enabled, selected, dragged) {
        const prefix = !enabled ? "disabled" : dragged ? "dragged" : selected ? "selected" : "";
        const key = prefix ? (prefix + role[0].toUpperCase() + role.slice(1) + "Color") : (role + "Color");
        return root[key];
    }

    function copy(overrides = {}) {
        const fields = [
            "containerColor", "contentColor", "leadingContentColor", "trailingContentColor", "overlineContentColor", "supportingContentColor",
            "disabledContainerColor", "disabledContentColor", "disabledLeadingContentColor", "disabledTrailingContentColor", "disabledOverlineContentColor", "disabledSupportingContentColor",
            "selectedContainerColor", "selectedContentColor", "selectedLeadingContentColor", "selectedTrailingContentColor", "selectedOverlineContentColor", "selectedSupportingContentColor",
            "draggedContainerColor", "draggedContentColor", "draggedLeadingContentColor", "draggedTrailingContentColor", "draggedOverlineContentColor", "draggedSupportingContentColor"
        ];
        const base = {};
        for (const f of fields) base[f] = root[f];
        return ListItemDefaults.colors(Object.assign(base, overrides));
    }
}
