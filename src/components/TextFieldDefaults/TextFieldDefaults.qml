pragma Singleton
import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root
    readonly property real minWidth: Appearance.textField.minWidth
    readonly property real minHeight: Appearance.textField.minHeight
    readonly property var shape: ({
        topStart: Appearance.textField.filledShape,
        topEnd: Appearance.textField.filledShape,
        bottomEnd: 0,
        bottomStart: 0
    })
    readonly property real roundedShape: Appearance.textField.radius
    readonly property real unfocusedIndicatorThickness: Appearance.textField.outlineWidth
    readonly property real focusedIndicatorThickness: Appearance.textField.focusedOutlineWidth

    readonly property Component _factory: Component { TextFieldColors { _outlined: false } }

    function colors(overrides = {}) {
        return _factory.createObject(null, overrides);
    }

    function tonalColors(overrides = {}) {
        const spec = Appearance.textField;
        const disFill = ColorScheme.applyAlpha(spec.disabledColor, 0.1);
        return _factory.createObject(null, Object.assign({
            focusedContainerColor: spec.containerColor,
            unfocusedContainerColor: spec.containerColor,
            disabledContainerColor: disFill,
            errorContainerColor: spec.errorContainerColor,
            focusedIndicatorColor: "transparent",
            unfocusedIndicatorColor: "transparent",
            disabledIndicatorColor: "transparent",
            errorIndicatorColor: "transparent",
            focusedLabelColor: spec.supportingColor,
            errorLabelColor: spec.errorContentColor,
            errorTrailingIconColor: spec.errorContentColor
        }, overrides));
    }

    function contentPaddingWithLabel(start = Appearance.textField.horizontalPadding,
                                     top = Appearance.textField.verticalPadding,
                                     end = Appearance.textField.horizontalPadding,
                                     bottom = Appearance.textField.verticalPadding) {
        return { start, top, end, bottom };
    }
    function contentPaddingWithoutLabel(start = Appearance.textField.horizontalPadding,
                                        top = Appearance.textField.inputPadding,
                                        end = Appearance.textField.horizontalPadding,
                                        bottom = Appearance.textField.inputPadding) {
        return { start, top, end, bottom };
    }
}
