import QtQuick

ListItemBase {
    readonly property bool _baseline: onClick === null && checked === undefined && selected === undefined
    shapes: _baseline ? ListItemDefaults.shapes({ shape: 0, selectedShape: 0, pressedShape: 0, focusedShape: 0, hoveredShape: 0, draggedShape: 0 }) : ListItemDefaults.shapes()
    colors: ListItemDefaults.colors()
}
