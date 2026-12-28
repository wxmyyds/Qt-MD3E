import QtQuick

MenuItemBase {
    id: root
    required property bool checked
    required property var onCheckedChange
    property Component checkedLeadingIcon: null
    property MenuItemShapes shapes: MenuDefaults.itemShapes()
    property SelectableMenuItemColors colors: MenuDefaults.selectableItemColors()
    readonly property bool _isMenuItem: true

    _expressive: true
    _checkableMode: true
    _selectedState: checked
    activeLeadingIcon: checkedLeadingIcon
    _shapeSpec: shapes ? shapes.resolve(checked) : 12
    _selectableColors: colors
    _activateFn: () => {
        if (typeof root.onCheckedChange === "function")
            root.onCheckedChange(!root.checked);
    }
}
