import QtQuick

ButtonBase {
    shape: ButtonDefaults.outlinedShape
    colors: ButtonDefaults.outlinedButtonColors()
    elevation: null
    border: ButtonDefaults.outlinedButtonBorder(enabled, Math.max(minContainerHeight, height))
}
