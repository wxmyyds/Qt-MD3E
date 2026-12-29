import QtQuick

MenuItemBase {
    id: root
    required property bool checked
    required property var onCheckedChange
    required property MenuItemShapes shapes
    property Component checkedLeadingIcon: null
    property SelectableMenuItemColors colors: MenuDefaults.selectableItemColors()

    _role: Accessible.CheckBox
    _selectedState: checked
    _activeLeadingIcon: checkedLeadingIcon
    _shapeSpec: checked ? shapes.selectedShape : shapes.shape
    _colors: colors
    _activateFn: () => root.onCheckedChange(!root.checked)
}
