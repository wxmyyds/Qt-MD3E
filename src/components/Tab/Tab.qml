import QtQuick

TabButton {
    property Component text: null
    property Component icon: null
    property Component content: null
    _label: text
    _symbol: icon
    _custom: content
}
