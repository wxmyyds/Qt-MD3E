import QtQuick
import MD3E.Theme

QtObject {
    id: root
    required property bool expanded
    property Flickable flickable: null
    property bool reverseLayout: false
    property real expandScrollDistanceThreshold: FloatingToolbarDefaults.scrollDistanceThreshold
    property real collapseScrollDistanceThreshold: FloatingToolbarDefaults.scrollDistanceThreshold
    signal expand()
    signal collapse()
    property real _previous: 0
    property real _distance: 0
    property bool _ready: false
    function _position() {
        if (!flickable) return 0;
        const range = Math.max(0, flickable.contentHeight + flickable.topMargin + flickable.bottomMargin - flickable.height);
        const position = Math.max(0, Math.min(range, flickable.contentY - flickable.originY + flickable.topMargin));
        return reverseLayout ? range - position : position;
    }
    function _reset() { _previous = _position(); _distance = 0; }
    function _scroll() {
        if (!_ready || !flickable) return;
        const position = _position(), delta = position - _previous;
        _previous = position;
        if (!delta) return;
        if ((_distance > 0) !== (delta > 0)) _distance = 0;
        _distance += delta;
        if (expanded && _distance >= Math.max(0, collapseScrollDistanceThreshold)) { _distance = 0; collapse(); }
        else if (!expanded && -_distance >= Math.max(0, expandScrollDistanceThreshold)) { _distance = 0; expand(); }
    }
    onExpandedChanged: _distance = 0
    onFlickableChanged: _reset()
    onReverseLayoutChanged: _reset()
    Component.onCompleted: { _reset(); _ready = true; }
    readonly property Connections _events: Connections {
        target: root.flickable
        function onContentYChanged() { root._scroll(); }
        function onOriginYChanged() { root._reset(); }
        function onContentHeightChanged() { root._reset(); }
        function onHeightChanged() { root._reset(); }
        function onTopMarginChanged() { root._reset(); }
        function onBottomMarginChanged() { root._reset(); }
    }
}
