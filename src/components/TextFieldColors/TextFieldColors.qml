import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root
    property bool _outlined: false
    readonly property color _disabledInk: ColorScheme.applyAlpha(Appearance.textField.disabledColor, Appearance.textField.disabledOpacity)
    readonly property color _disabledOutline: ColorScheme.applyAlpha(Appearance.textField.disabledColor, Appearance.textField.disabledOutlineOpacity)
    readonly property color _disabledFill: ColorScheme.applyAlpha(Appearance.textField.disabledColor, Appearance.textField.disabledContainerOpacity)

    property color focusedTextColor: Appearance.textField.inputColor
    property color unfocusedTextColor: Appearance.textField.inputColor
    property color disabledTextColor: _disabledInk
    property color errorTextColor: Appearance.textField.inputColor

    property color focusedContainerColor: _outlined ? "transparent" : Appearance.textField.filledContainerColor
    property color unfocusedContainerColor: _outlined ? "transparent" : Appearance.textField.filledContainerColor
    property color disabledContainerColor: _outlined ? "transparent" : _disabledFill
    property color errorContainerColor: _outlined ? "transparent" : Appearance.textField.filledContainerColor

    property color focusedIndicatorColor: Appearance.textField.focusedIndicatorColor
    property color unfocusedIndicatorColor: _outlined ? Appearance.textField.outlinedBorderColor : Appearance.textField.unfocusedIndicatorColor
    property color disabledIndicatorColor: _outlined ? _disabledOutline : _disabledInk
    property color errorIndicatorColor: Appearance.textField.errorColor

    property color focusedLeadingIconColor: Appearance.textField.supportingColor
    property color unfocusedLeadingIconColor: Appearance.textField.supportingColor
    property color disabledLeadingIconColor: _disabledInk
    property color errorLeadingIconColor: Appearance.textField.supportingColor

    property color focusedTrailingIconColor: Appearance.textField.supportingColor
    property color unfocusedTrailingIconColor: Appearance.textField.supportingColor
    property color disabledTrailingIconColor: _disabledInk
    property color errorTrailingIconColor: Appearance.textField.errorColor

    property color focusedLabelColor: Appearance.textField.focusedLabelColor
    property color unfocusedLabelColor: Appearance.textField.supportingColor
    property color disabledLabelColor: _disabledInk
    property color errorLabelColor: Appearance.textField.errorColor

    property color focusedPlaceholderColor: Appearance.textField.supportingColor
    property color unfocusedPlaceholderColor: Appearance.textField.supportingColor
    property color disabledPlaceholderColor: _disabledInk
    property color errorPlaceholderColor: Appearance.textField.supportingColor

    property color focusedSupportingTextColor: Appearance.textField.supportingColor
    property color unfocusedSupportingTextColor: Appearance.textField.supportingColor
    property color disabledSupportingTextColor: _disabledInk
    property color errorSupportingTextColor: Appearance.textField.errorColor

    property color focusedPrefixColor: Appearance.textField.supportingColor
    property color unfocusedPrefixColor: Appearance.textField.supportingColor
    property color disabledPrefixColor: _disabledInk
    property color errorPrefixColor: Appearance.textField.supportingColor

    property color focusedSuffixColor: Appearance.textField.supportingColor
    property color unfocusedSuffixColor: Appearance.textField.supportingColor
    property color disabledSuffixColor: _disabledInk
    property color errorSuffixColor: Appearance.textField.supportingColor

    property color cursorColor: Appearance.textField.cursorColor
    property color errorCursorColor: Appearance.textField.errorColor
    property var textSelectionColors: ({ backgroundColor: Appearance.textField.selectionColor, handleColor: Appearance.textField.cursorColor })

    function copy(overrides = {}) {
        const values = { cursorColor, errorCursorColor, textSelectionColors };
        for (const role of ["Text", "Container", "Indicator", "LeadingIcon", "TrailingIcon",
                            "Label", "Placeholder", "SupportingText", "Prefix", "Suffix"]) {
            for (const state of ["focused", "unfocused", "disabled", "error"]) {
                const key = state + role + "Color";
                values[key] = root[key];
            }
        }
        return (_outlined ? OutlinedTextFieldDefaults : TextFieldDefaults).colors(Object.assign(values, overrides));
    }
}
