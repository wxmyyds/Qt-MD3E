import QtQuick

QtObject {
    id: root
    required property bool expanded
    property Flickable flickable: null
    property bool reverseLayout: false
    property real expandScrollDistanceThreshold: FloatingToolbarDefaults.scrollDistanceThreshold
    property real collapseScrollDistanceThreshold: FloatingToolbarDefaults.scrollDistanceThreshold
    signal expand()
    signal collapse()
    property real _previousY: 0
    property real _distance: 0
    property bool _ready: false
    function _reset() {
        _previousY = flickable?.contentY ?? 0;
        _distance = 0;
    }
    function _scroll() {
        if (!_ready || !flickable) return;
        // A ListView can update its estimated origin and range before emitting
        // contentYChanged. Clamp both endpoints against the same current bounds.
        const top = flickable.originY - flickable.topMargin;
        const bottom = Math.max(top, flickable.originY + flickable.contentHeight + flickable.bottomMargin - flickable.height);
        const y = flickable.contentY;
        const delta = Math.max(top, Math.min(bottom, y)) - Math.max(top, Math.min(bottom, _previousY));
        _previousY = y;
        if (!delta) return;
        // Measure net travel from the last extreme, not consecutive same-sign events.
        const travel = expanded !== reverseLayout ? delta : -delta;
        _distance = Math.max(0, _distance + travel);
        const threshold = expanded ? collapseScrollDistanceThreshold : expandScrollDistanceThreshold;
        if (travel <= 0 || _distance < Math.max(0, threshold)) return;
        _distance = 0;
        if (expanded) collapse();
        else expand();
    }
    onExpandedChanged: _distance = 0
    onExpandScrollDistanceThresholdChanged: _distance = 0
    onCollapseScrollDistanceThresholdChanged: _distance = 0
    onFlickableChanged: _reset()
    onReverseLayoutChanged: _reset()
    Component.onCompleted: { _reset(); _ready = true; }
    readonly property Connections _events: Connections {
        target: root.flickable
        function onContentYChanged() { root._scroll(); }
    }
}
