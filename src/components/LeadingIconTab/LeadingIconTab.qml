import QtQuick

TabButton {
    required property Component text
    required property Component icon
    _label: text
    _symbol: icon
    _leading: true
}
