pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    readonly property real minWidth: Appearance.textField.minWidth
    readonly property real minHeight: Appearance.textField.minHeight
    readonly property real roundedShape: Appearance.textField.radius
    readonly property Component _factory: Component { TextFieldColors { _outlined: false } }

    function tonalColors(overrides = {}) {
        return _factory.createObject(null, overrides);
    }

    function contentPaddingWithLabel(start = Appearance.textField.horizontalPadding,
                                     top = Appearance.textField.verticalPadding,
                                     end = Appearance.textField.horizontalPadding,
                                     bottom = Appearance.textField.verticalPadding) {
        return {start, top, end, bottom};
    }
    function contentPaddingWithoutLabel(start = Appearance.textField.horizontalPadding,
                                        top = Appearance.textField.inputPadding,
                                        end = Appearance.textField.horizontalPadding,
                                        bottom = Appearance.textField.inputPadding) {
        return {start, top, end, bottom};
    }
}
