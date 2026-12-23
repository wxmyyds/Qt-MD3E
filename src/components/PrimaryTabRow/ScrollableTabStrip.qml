import QtQuick

TabStrip {
    id: root
    property real edgePadding: TabRowDefaults.scrollableTabRowEdgeStartPadding
    property real minTabWidth: TabRowDefaults.scrollableTabRowMinTabWidth
    property QtObject scrollState: QtObject {
        property real value: 0
        readonly property real maxValue: root._range
        readonly property bool isScrollInProgress: root._moving
    }
    _state: scrollState
    _edge: Math.max(0, edgePadding)
    _minimum: Math.max(0, minTabWidth)
}
