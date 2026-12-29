import QtQuick

SearchOverlay {
    property real shape: SearchBarDefaults.dockedShape
    _full: false
    _connected: true
    _shape: SearchBarDefaults.inputFieldShape
    _dropdownShape: shape
    _gap: 0
    _maxRatio: 2 / 3
}
