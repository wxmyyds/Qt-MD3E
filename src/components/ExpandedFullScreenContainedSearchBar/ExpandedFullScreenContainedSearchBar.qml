import QtQuick

SearchOverlay {
    property real collapsedShape: SearchBarDefaults.inputFieldShape
    property rect windowInsets: SearchBarDefaults.windowInsets
    _full: true
    _contained: true
    _shape: collapsedShape
    _dropdownShape: 0
    _insets: windowInsets
    colors: SearchBarDefaults.containedColors()
}
