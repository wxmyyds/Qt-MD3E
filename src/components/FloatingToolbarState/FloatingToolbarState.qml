import QtQuick

AppBarScrollState {
    id: root
    property alias initialOffsetLimit: root._initialLimit
    property alias initialOffset: root._initialOffset
    property alias offsetLimit: root._barLimit
    property alias offset: root._barOffset
}
