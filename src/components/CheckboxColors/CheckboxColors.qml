import QtQuick
import MD3E.Color
import MD3E.Theme

QtObject {
    id: root
    readonly property color _disabledInk: ColorScheme.applyAlpha(Theme.colors.onSurface, Appearance.checkBox.disabledOpacity)

    property color checkedCheckmarkColor: Theme.colors.onPrimary
    property color uncheckedCheckmarkColor: "transparent"
    property color checkedBoxColor: Theme.colors.primary
    property color uncheckedBoxColor: "transparent"
    property color disabledCheckedBoxColor: _disabledInk
    property color disabledUncheckedBoxColor: "transparent"
    property color disabledIndeterminateBoxColor: _disabledInk
    property color checkedBorderColor: Theme.colors.primary
    property color uncheckedBorderColor: Theme.colors.onSurfaceVariant
    property color disabledBorderColor: _disabledInk
    property color disabledUncheckedBorderColor: _disabledInk
    property color disabledIndeterminateBorderColor: _disabledInk

    function copy(overrides = {}) {
        const fields = [
            "checkedCheckmarkColor", "uncheckedCheckmarkColor",
            "checkedBoxColor", "uncheckedBoxColor",
            "disabledCheckedBoxColor", "disabledUncheckedBoxColor", "disabledIndeterminateBoxColor",
            "checkedBorderColor", "uncheckedBorderColor",
            "disabledBorderColor", "disabledUncheckedBorderColor", "disabledIndeterminateBorderColor"
        ];
        const base = {};
        for (const f of fields) base[f] = root[f];
        return CheckboxDefaults.colors(Object.assign(base, overrides));
    }
}
