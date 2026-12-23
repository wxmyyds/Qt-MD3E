import QtQuick
import MD3E.Theme
import MD3E.Color

QtObject {
    id: root
    readonly property QtObject _spec: Appearance.slider

    property color thumbColor: _spec.handleColor
    property color activeTrackColor: _spec.activeTrackColor
    property color activeTickColor: _spec.activeTickColor
    property color inactiveTrackColor: _spec.inactiveTrackColor
    property color inactiveTickColor: _spec.inactiveTickColor

    property color disabledThumbColor: ColorScheme.applyAlpha(_spec.disabledColor, _spec.disabledHandleOpacity)
    property color disabledActiveTrackColor: ColorScheme.applyAlpha(_spec.disabledColor, _spec.disabledActiveOpacity)
    property color disabledActiveTickColor: _spec.disabledActiveTickColor
    property color disabledInactiveTrackColor: ColorScheme.applyAlpha(_spec.disabledColor, _spec.disabledInactiveOpacity)
    property color disabledInactiveTickColor: ColorScheme.applyAlpha(_spec.disabledColor, _spec.disabledActiveOpacity)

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
}
