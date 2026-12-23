import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root
    property bool _outlined: false
    readonly property color _disabled: ColorScheme.applyAlpha(Appearance.textField.disabledColor, Appearance.textField.disabledOpacity)

    property color focusedTextColor: Appearance.textField.inputColor
    property color unfocusedTextColor: Appearance.textField.inputColor
    property color disabledTextColor: _disabled
    property color errorTextColor: Appearance.textField.inputColor
    property color focusedContainerColor: _outlined ? "transparent" : Appearance.textField.containerColor
    property color unfocusedContainerColor: _outlined ? "transparent" : Appearance.textField.containerColor
    property color disabledContainerColor: _outlined ? "transparent" : ColorScheme.applyAlpha(Appearance.textField.disabledColor, Appearance.textField.disabledContainerOpacity)
    property color errorContainerColor: _outlined ? "transparent" : Appearance.textField.errorContainerColor
    property color focusedIndicatorColor: _outlined ? Appearance.textField.outlineColor : "transparent"
    property color unfocusedIndicatorColor: _outlined ? Appearance.textField.outlineColor : "transparent"
    property color disabledIndicatorColor: _outlined ? _disabled : "transparent"
    property color errorIndicatorColor: _outlined ? Appearance.textField.errorColor : "transparent"
    property color focusedLeadingIconColor: Appearance.textField.supportingColor
    property color unfocusedLeadingIconColor: Appearance.textField.supportingColor
    property color disabledLeadingIconColor: _disabled
    property color errorLeadingIconColor: Appearance.textField.supportingColor
    property color focusedTrailingIconColor: Appearance.textField.supportingColor
    property color unfocusedTrailingIconColor: Appearance.textField.supportingColor
    property color disabledTrailingIconColor: _disabled
    property color errorTrailingIconColor: _outlined ? Appearance.textField.errorColor : Appearance.textField.errorContentColor
    property color focusedLabelColor: Appearance.textField.supportingColor
    property color unfocusedLabelColor: Appearance.textField.supportingColor
    property color disabledLabelColor: _disabled
    property color errorLabelColor: _outlined ? Appearance.textField.errorColor : Appearance.textField.errorContentColor
    property color focusedPlaceholderColor: Appearance.textField.supportingColor
    property color unfocusedPlaceholderColor: Appearance.textField.supportingColor
    property color disabledPlaceholderColor: _disabled
    property color errorPlaceholderColor: Appearance.textField.supportingColor
    property color focusedSupportingTextColor: Appearance.textField.supportingColor
    property color unfocusedSupportingTextColor: Appearance.textField.supportingColor
    property color disabledSupportingTextColor: _disabled
    property color errorSupportingTextColor: Appearance.textField.errorColor
    property color focusedPrefixColor: Appearance.textField.inputColor
    property color unfocusedPrefixColor: Appearance.textField.inputColor
    property color disabledPrefixColor: _disabled
    property color errorPrefixColor: Appearance.textField.inputColor
    property color focusedSuffixColor: Appearance.textField.inputColor
    property color unfocusedSuffixColor: Appearance.textField.inputColor
    property color disabledSuffixColor: _disabled
    property color errorSuffixColor: Appearance.textField.inputColor
    property color cursorColor: Appearance.textField.cursorColor
    property color errorCursorColor: Appearance.textField.errorColor
    property var textSelectionColors: ({backgroundColor: Appearance.textField.selectionColor, handleColor: Appearance.textField.cursorColor})

    function copy(overrides = {}) {
        const values = {cursorColor, errorCursorColor, textSelectionColors};
        for (const role of ["Text", "Container", "Indicator", "LeadingIcon", "TrailingIcon",
                            "Label", "Placeholder", "SupportingText", "Prefix", "Suffix"]) {
            for (const state of ["focused", "unfocused", "disabled", "error"]) {
                const key = state + role + "Color";
                values[key] = root[key];
            }
        }
        return (_outlined ? OutlinedTextFieldDefaults : TextFieldDefaults).tonalColors(Object.assign(values, overrides));
    }
}
