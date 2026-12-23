pragma Singleton
import QtQuick
import MD3E.Theme

QtObject {
    readonly property real minWidth: Appearance.textField.minWidth
    readonly property real minHeight: Appearance.textField.minHeight
    readonly property real roundedShape: Appearance.textField.radius
    readonly property real unfocusedBorderThickness: Appearance.textField.outlineWidth
    readonly property real focusedBorderThickness: Appearance.textField.outlineWidth
    readonly property Component _factory: Component { TextFieldColors { _outlined: true } }

    function tonalColors(overrides = {}) {
        return _factory.createObject(null, overrides);
    }

    function contentPaddingWithLabel(...args) {
        return TextFieldDefaults.contentPaddingWithLabel(...args);
    }
    function contentPaddingWithoutLabel(...args) {
        return TextFieldDefaults.contentPaddingWithoutLabel(...args);
    }
}
