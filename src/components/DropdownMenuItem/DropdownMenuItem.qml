import QtQuick

MenuItemBase {
    id: root
    required property var onClick
    property var shape: 0
    property MenuItemColors colors: MenuDefaults.itemColors()
    readonly property bool _isMenuItem: true

    _expressive: shape !== 0 || supportingText !== null || trailingContent !== null
    _shapeSpec: shape
    _classicColors: colors
    _activateFn: onClick
}
