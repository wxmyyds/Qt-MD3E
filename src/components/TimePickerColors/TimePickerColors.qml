import QtQuick
import MD3E.Theme

QtObject {
    id: root
    property color clockDialColor: Theme.colors.surfaceContainerHighest
    property color selectorColor: Theme.colors.primary
    property color containerColor: Theme.colors.surfaceContainerHigh
    property color periodSelectorBorderColor: Theme.colors.outline
    property color clockDialSelectedContentColor: Theme.colors.onPrimary
    property color clockDialUnselectedContentColor: Theme.colors.onSurface
    property color periodSelectorSelectedContainerColor: Theme.colors.tertiaryContainer
    property color periodSelectorUnselectedContainerColor: "transparent"
    property color periodSelectorSelectedContentColor: Theme.colors.onTertiaryContainer
    property color periodSelectorUnselectedContentColor: Theme.colors.onSurfaceVariant
    property color timeSelectorSelectedContainerColor: Theme.colors.primaryContainer
    property color timeSelectorUnselectedContainerColor: Theme.colors.surfaceContainerHighest
    property color timeSelectorSelectedContentColor: Theme.colors.onPrimaryContainer
    property color timeSelectorUnselectedContentColor: Theme.colors.onSurface

    function copy(overrides = {}) {
        const fields = [
            "clockDialColor", "selectorColor", "containerColor", "periodSelectorBorderColor",
            "clockDialSelectedContentColor", "clockDialUnselectedContentColor",
            "periodSelectorSelectedContainerColor", "periodSelectorUnselectedContainerColor",
            "periodSelectorSelectedContentColor", "periodSelectorUnselectedContentColor",
            "timeSelectorSelectedContainerColor", "timeSelectorUnselectedContainerColor",
            "timeSelectorSelectedContentColor", "timeSelectorUnselectedContentColor"
        ];
        const base = {};
        for (const f of fields) base[f] = root[f];
        return TimePickerDefaults.colors(Object.assign(base, overrides));
    }
}
