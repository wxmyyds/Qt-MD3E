import QtQuick

QtObject {
    required property color textColor
    required property color leadingIconColor
    required property color trailingIconColor
    required property color disabledTextColor
    required property color disabledLeadingIconColor
    required property color disabledTrailingIconColor
    property color containerColor: "transparent"
    property color disabledContainerColor: "transparent"

    function copy(overrides = {}) {
        return MenuDefaults._itemColorsFactory.createObject(null, {
            textColor: overrides.textColor ?? textColor,
            containerColor: overrides.containerColor ?? containerColor,
            leadingIconColor: overrides.leadingIconColor ?? leadingIconColor,
            trailingIconColor: overrides.trailingIconColor ?? trailingIconColor,
            disabledTextColor: overrides.disabledTextColor ?? disabledTextColor,
            disabledContainerColor: overrides.disabledContainerColor ?? disabledContainerColor,
            disabledLeadingIconColor: overrides.disabledLeadingIconColor ?? disabledLeadingIconColor,
            disabledTrailingIconColor: overrides.disabledTrailingIconColor ?? disabledTrailingIconColor
        });
    }
}
