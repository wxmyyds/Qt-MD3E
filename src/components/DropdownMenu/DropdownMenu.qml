pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Theme

MenuPopupBase {
    id: root

    property point offset: Qt.point(0, 0)
    property QtObject scrollState: QtObject {
        property real value: 0
        readonly property real maxValue: root._range
        readonly property bool isScrollInProgress: root._moving
    }
    property real shape: MenuDefaults.shape
    property color containerColor: MenuDefaults.containerColor
    property real tonalElevation: MenuDefaults.tonalElevation
    property real shadowElevation: MenuDefaults.shadowElevation
    property var border: null

    _scrollState: scrollState
    _provider: DropdownMenuPopupPositionProvider {
        _offset: root.offset
        _horizontalMargin: 0
    }
    _surface: SearchSurface {
        objectName: "dropdownMenuSurface"
        radius: root.shape
        baseColor: root.containerColor
        tonalElevation: root.tonalElevation
        shadowElevation: root.shadowElevation
        shadowColor: Theme.colors.shadow
        border.width: root.border?.width ?? 0
        border.color: root.border?.color ?? "transparent"
    }
}
