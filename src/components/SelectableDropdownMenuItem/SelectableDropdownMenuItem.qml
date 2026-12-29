import QtQuick

MenuItemBase {
    required property bool selected
    required property var onClick
    required property MenuItemShapes shapes
    property Component selectedLeadingIcon: null
    property SelectableMenuItemColors colors: MenuDefaults.selectableItemColors()

    _role: Accessible.RadioButton
    _selectedState: selected
    _activeLeadingIcon: selectedLeadingIcon
    _shapeSpec: selected ? shapes.selectedShape : shapes.shape
    _colors: colors
    _activateFn: onClick
}
