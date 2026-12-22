import QtQuick

AppBarScrollState {
    id: root
    property alias initialScrollOffsetLimit: root._initialLimit
    property alias initialScrollOffset: root._initialOffset
    property alias scrollOffsetLimit: root._barLimit
    property alias scrollOffset: root._barOffset
}
