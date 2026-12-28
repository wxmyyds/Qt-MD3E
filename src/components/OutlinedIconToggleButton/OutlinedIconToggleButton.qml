import QtQuick

IconToggleButtonBase {
    shape: IconButtonDefaults.outlinedShape
    colors: shapes ? IconButtonDefaults.outlinedIconToggleButtonVibrantColors() : IconButtonDefaults.outlinedIconToggleButtonColors()
    border: shapes
        ? IconButtonDefaults.outlinedIconToggleButtonVibrantBorder(enabled, checked, containerSize.height)
        : IconButtonDefaults.outlinedIconToggleButtonBorder(enabled, checked, containerSize.height)
}
