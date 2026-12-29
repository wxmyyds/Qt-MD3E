import QtQuick

IconButtonBase {
    shape: IconButtonDefaults.outlinedShape
    colors: IconButtonDefaults.outlinedIconButtonColors()
    border: IconButtonDefaults.outlinedIconButtonBorder(enabled, containerSize.height)
}
