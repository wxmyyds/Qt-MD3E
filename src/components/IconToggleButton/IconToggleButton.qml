import QtQuick

IconToggleButtonBase {
    shape: IconButtonDefaults.standardShape
    colors: shapes ? IconButtonDefaults.iconToggleButtonVibrantColors() : IconButtonDefaults.iconToggleButtonColors()
}
