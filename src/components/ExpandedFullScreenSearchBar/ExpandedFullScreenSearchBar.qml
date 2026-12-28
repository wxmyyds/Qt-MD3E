import QtQuick

SearchOverlay {
    property real collapsedShape: SearchBarDefaults.inputFieldShape
    property real fullScreenShape: SearchBarDefaults.fullScreenShape
    property rect windowInsets: SearchBarDefaults.windowInsets
    _full: true
    _contained: false
    _shape: collapsedShape
    _dropdownShape: fullScreenShape
    _insets: windowInsets
}
