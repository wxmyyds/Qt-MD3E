import QtQuick

MenuItemBase {
    id: root
    required property bool selected
    required property var onClick
    property Component selectedLeadingIcon: null
    property MenuItemShapes shapes: MenuDefaults.itemShapes()
    property SelectableMenuItemColors colors: MenuDefaults.selectableItemColors()
    readonly property bool _isMenuItem: true

    _expressive: true
    _selectableMode: true
    _selectedState: selected
    activeLeadingIcon: selectedLeadingIcon
    _shapeSpec: shapes ? shapes.resolve(selected) : 12
    _selectableColors: colors
    _activateFn: onClick
}
