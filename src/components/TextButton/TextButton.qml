import QtQuick

ButtonBase {
    shape: ButtonDefaults.textShape
    colors: ButtonDefaults.textButtonColors()
    elevation: null
    contentPadding: shapes ? ButtonDefaults.contentPaddingFor(_baseHeight) : ButtonDefaults.textButtonContentPadding
    _useToolbarContentColor: true
}
