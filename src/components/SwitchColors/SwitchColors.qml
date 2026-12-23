import QtQuick
import MD3E.Theme
import MD3E.Color

QtObject {
    property color checkedThumbColor: Appearance.switchControl.checkedThumbColor
    property color checkedTrackColor: Appearance.switchControl.checkedTrackColor
    property color checkedBorderColor: Appearance.switchControl.checkedBorderColor
    property color checkedIconColor: Appearance.switchControl.checkedIconColor
    property color uncheckedThumbColor: Appearance.switchControl.uncheckedThumbColor
    property color uncheckedTrackColor: Appearance.switchControl.uncheckedTrackColor
    property color uncheckedBorderColor: Appearance.switchControl.uncheckedBorderColor
    property color uncheckedIconColor: Appearance.switchControl.uncheckedIconColor

    property color disabledCheckedThumbColor: Appearance.switchControl.surfaceColor
    property color disabledCheckedTrackColor: _overSurface(Appearance.switchControl.disabledColor, Appearance.switchControl.disabledTrackOpacity)
    property color disabledCheckedBorderColor: "transparent"
    property color disabledCheckedIconColor: _overSurface(Appearance.switchControl.disabledColor, Appearance.switchControl.disabledContentOpacity)
    property color disabledUncheckedThumbColor: _overSurface(Appearance.switchControl.disabledColor, Appearance.switchControl.disabledContentOpacity)
    property color disabledUncheckedTrackColor: _overSurface(Appearance.switchControl.disabledContainerColor, Appearance.switchControl.disabledTrackOpacity)
    property color disabledUncheckedBorderColor: _overSurface(Appearance.switchControl.disabledColor, Appearance.switchControl.disabledTrackOpacity)
    property color disabledUncheckedIconColor: _overSurface(Appearance.switchControl.disabledContainerColor, Appearance.switchControl.disabledContentOpacity)

    function _overSurface(color, opacity) {
        return Qt.tint(Appearance.switchControl.surfaceColor, ColorScheme.applyAlpha(color, opacity));
    }

    function copy(overrides = {}) {
        return SwitchDefaults.colors(Object.assign({
            checkedThumbColor: checkedThumbColor,
            checkedTrackColor: checkedTrackColor,
            checkedBorderColor: checkedBorderColor,
            checkedIconColor: checkedIconColor,
            uncheckedThumbColor: uncheckedThumbColor,
            uncheckedTrackColor: uncheckedTrackColor,
            uncheckedBorderColor: uncheckedBorderColor,
            uncheckedIconColor: uncheckedIconColor,
            disabledCheckedThumbColor: disabledCheckedThumbColor,
            disabledCheckedTrackColor: disabledCheckedTrackColor,
            disabledCheckedBorderColor: disabledCheckedBorderColor,
            disabledCheckedIconColor: disabledCheckedIconColor,
            disabledUncheckedThumbColor: disabledUncheckedThumbColor,
            disabledUncheckedTrackColor: disabledUncheckedTrackColor,
            disabledUncheckedBorderColor: disabledUncheckedBorderColor,
            disabledUncheckedIconColor: disabledUncheckedIconColor
        }, overrides));
    }
}
