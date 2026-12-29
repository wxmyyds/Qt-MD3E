pragma Singleton
import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root
    readonly property real minWidth: Appearance.textField.minWidth
    readonly property real minHeight: Appearance.textField.minHeight
    readonly property real shape: Appearance.textField.outlinedShape
    readonly property real roundedShape: Appearance.textField.radius
    readonly property real unfocusedBorderThickness: Appearance.textField.outlineWidth
    readonly property real focusedBorderThickness: Appearance.textField.focusedOutlineWidth

    readonly property Component _factory: Component { TextFieldColors { _outlined: true } }

    function _mapBorderAliases(overrides) {
        const out = Object.assign({}, overrides);
        for (const st of ["focused", "unfocused", "disabled", "error"]) {
            const borderKey = st + "BorderColor";
            const indKey = st + "IndicatorColor";
            if (borderKey in out && !(indKey in out)) {
                out[indKey] = out[borderKey];
                delete out[borderKey];
            }
        }
        return out;
    }

    function colors(overrides = {}) {
        return _factory.createObject(null, _mapBorderAliases(overrides));
    }

    function tonalColors(overrides = {}) {
        const spec = Appearance.textField;
        const dis = ColorScheme.applyAlpha(spec.disabledColor, spec.disabledOpacity);
        return _factory.createObject(null, Object.assign({
            focusedIndicatorColor: spec.outlineColor,
            unfocusedIndicatorColor: spec.outlineColor,
            disabledIndicatorColor: dis,
            errorIndicatorColor: spec.errorColor,
            focusedLabelColor: spec.supportingColor
        }, _mapBorderAliases(overrides)));
    }

    function contentPaddingWithLabel(...args) {
        return TextFieldDefaults.contentPaddingWithLabel(...args);
    }
    function contentPaddingWithoutLabel(...args) {
        return TextFieldDefaults.contentPaddingWithoutLabel(...args);
    }
}
