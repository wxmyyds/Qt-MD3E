import QtQuick

AppBarScrollState {
    id: root
    property alias initialHeightOffsetLimit: root._initialLimit
    property alias initialHeightOffset: root._initialOffset
    property alias heightOffsetLimit: root._barLimit
    property alias heightOffset: root._barOffset
    readonly property real collapsedFraction: _fraction
    readonly property real overlappedFraction: _overlap
}
