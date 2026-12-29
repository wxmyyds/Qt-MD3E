import QtQuick

QtObject {
    required property color textColor
    required property color containerColor
    required property color leadingIconColor
    required property color trailingContentColor
    required property color disabledTextColor
    required property color disabledContainerColor
    required property color disabledLeadingIconColor
    required property color disabledTrailingContentColor
    required property color selectedTextColor
    required property color selectedContainerColor
    required property color selectedLeadingIconColor
    required property color selectedTrailingContentColor

    function copy(overrides = {}) {
        return MenuDefaults.selectableItemColors({
            textColor: overrides.textColor ?? textColor,
            containerColor: overrides.containerColor ?? containerColor,
            leadingIconColor: overrides.leadingIconColor ?? leadingIconColor,
            trailingContentColor: overrides.trailingContentColor ?? trailingContentColor,
            disabledTextColor: overrides.disabledTextColor ?? disabledTextColor,
            disabledContainerColor: overrides.disabledContainerColor ?? disabledContainerColor,
            disabledLeadingIconColor: overrides.disabledLeadingIconColor ?? disabledLeadingIconColor,
            disabledTrailingContentColor: overrides.disabledTrailingContentColor ?? disabledTrailingContentColor,
            selectedTextColor: overrides.selectedTextColor ?? selectedTextColor,
            selectedContainerColor: overrides.selectedContainerColor ?? selectedContainerColor,
            selectedLeadingIconColor: overrides.selectedLeadingIconColor ?? selectedLeadingIconColor,
            selectedTrailingContentColor: overrides.selectedTrailingContentColor ?? selectedTrailingContentColor
        });
    }
}
