import QtQuick
import MD3E.Theme
import MD3E.Color

QtObject {
    id: root

    property color thumbColor: Appearance.slider.handleColor
    property color activeTrackColor: Appearance.slider.activeTrackColor
    property color activeTickColor: Appearance.slider.activeTickColor
    property color inactiveTrackColor: Appearance.slider.inactiveTrackColor
    property color inactiveTickColor: Appearance.slider.inactiveTickColor

    readonly property color _disabledThumbRaw: ColorScheme.applyAlpha(Appearance.slider.disabledColor, Appearance.slider.disabledHandleOpacity)
    property color disabledThumbColor: Qt.rgba(
        _disabledThumbRaw.r * _disabledThumbRaw.a + Theme.colors.surface.r * (1 - _disabledThumbRaw.a),
        _disabledThumbRaw.g * _disabledThumbRaw.a + Theme.colors.surface.g * (1 - _disabledThumbRaw.a),
        _disabledThumbRaw.b * _disabledThumbRaw.a + Theme.colors.surface.b * (1 - _disabledThumbRaw.a),
        1.0
    )
    property color disabledActiveTrackColor: ColorScheme.applyAlpha(Appearance.slider.disabledColor, Appearance.slider.disabledActiveOpacity)
    property color disabledActiveTickColor: ColorScheme.applyAlpha(Appearance.slider.disabledColor, Appearance.slider.disabledInactiveOpacity)
    property color disabledInactiveTrackColor: ColorScheme.applyAlpha(Appearance.slider.disabledColor, Appearance.slider.disabledInactiveOpacity)
    property color disabledInactiveTickColor: ColorScheme.applyAlpha(Appearance.slider.disabledColor, Appearance.slider.disabledActiveOpacity)

    function resolvedThumbColor(enabled) {
        return enabled ? thumbColor : disabledThumbColor;
    }

    function resolvedTrackColor(enabled, active) {
        if (enabled) return active ? activeTrackColor : inactiveTrackColor;
        return active ? disabledActiveTrackColor : disabledInactiveTrackColor;
    }

    function resolvedTickColor(enabled, active) {
        if (enabled) return active ? activeTickColor : inactiveTickColor;
        return active ? disabledActiveTickColor : disabledInactiveTickColor;
    }

    function copy(overrides = {}) {
        const fields = [
            "thumbColor", "activeTrackColor", "activeTickColor", "inactiveTrackColor", "inactiveTickColor",
            "disabledThumbColor", "disabledActiveTrackColor", "disabledActiveTickColor",
            "disabledInactiveTrackColor", "disabledInactiveTickColor"
        ];
        const base = {};
        for (const f of fields) base[f] = root[f];
        return SliderDefaults.colors(Object.assign(base, overrides));
    }
}
