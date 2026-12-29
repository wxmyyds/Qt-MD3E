import QtQuick

MenuItemBase {
    required property var onClick
    // QML has one type for both overloads. An explicit square shape is Expressive too.
    property var shape: null
    property Component trailingIcon: null
    property MenuItemColors colors: MenuDefaults.itemColors()

    _expressive: shape !== null && shape !== undefined
    _role: _expressive ? Accessible.Button : Accessible.MenuItem
    _shapeSpec: _expressive ? shape : 0
    _trailing: _expressive ? trailingContent : trailingIcon
    _colors: colors
    _activateFn: onClick
}
