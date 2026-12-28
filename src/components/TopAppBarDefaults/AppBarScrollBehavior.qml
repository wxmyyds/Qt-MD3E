import QtQuick
import MD3E.Theme

QtObject {
    id: root
    enum Mode { Pinned, EnterAlways, ExitUntilCollapsed }
    property Flickable flickable: null
    property bool canScroll: true
    property bool reverseLayout: false
    readonly property bool _draggable: canScroll && _mode !== AppBarScrollBehavior.Pinned && _limit < 0 && !!_barState
    property QtObject snapAnimationSpec: Appearance.animation.expressiveEffects

    property AppBarScrollState _barState
    property int _mode: AppBarScrollBehavior.EnterAlways
    property real _limit: 0
    readonly property real _offset: _barState && _mode !== AppBarScrollBehavior.Pinned ? _barState._barOffset : 0
    readonly property bool _scrolled: !!_barState && _barState._overlap > 0.01
    property bool _ready: false

    // Observe native movement, including kinetic scrolling. A rebound is not a reversal.
    function _distance() {
        const range = Math.max(0, flickable.contentHeight + flickable.topMargin + flickable.bottomMargin - flickable.height);
        const position = flickable.contentY - flickable.originY + flickable.topMargin;
        return Math.max(0, Math.min(range, reverseLayout ? range - position : position));
    }
    function _attach() {
        if (!_ready) return;
        _snap.stop();
        // Zero means the owner has not supplied its measured travel yet.
        _measured = !!_barState && _limit < 0;
        if (!_measured) return;
        _barState._barLimit = _limit;
        if (!canScroll || !flickable) return;
        const distance = _distance();
        _barState.contentOffset = -distance;
        if (_mode !== AppBarScrollBehavior.Pinned) _barState._barOffset = -distance;
    }
    function _scroll() {
        if (!_ready || !_barState || _limit >= 0 || !canScroll) return;
        const distance = _distance();
        const delta = -distance - _barState.contentOffset;
        if (delta === 0) return;
        _snap.stop();
        _barState.contentOffset = -distance;
        if (_mode === AppBarScrollBehavior.Pinned) return;
        if (distance === 0) _barState._barOffset = 0;
        else if (delta < 0 || _mode === AppBarScrollBehavior.EnterAlways)
            _barState._barOffset += delta;
    }
    function _settle() {
        if (!canScroll || !_barState || _limit >= 0 || !snapAnimationSpec
                || _mode === AppBarScrollBehavior.Pinned) return;
        const fraction = _barState._fraction;
        // A short flick must settle at the endpoint, not leave a residual offset.
        if (fraction < 0.01) {
            _barState._barOffset = 0;
            return;
        }
        if (fraction === 1) return;
        _snap.to = fraction < 0.5 ? 0 : _limit;
        _snap.duration = snapAnimationSpec.duration;
        _snap.easing.type = snapAnimationSpec.type;
        _snap.easing.bezierCurve = snapAnimationSpec.bezierCurve;
        _snap.start();
    }
    onReverseLayoutChanged: _attach()
    onFlickableChanged: _attach()
    onCanScrollChanged: _attach()
    on_BarStateChanged: _attach()
    property bool _measured: false
    on_LimitChanged: {
        if (!_ready || !_barState || _limit >= 0 || !_measured) {
            _attach();
            return;
        }
        // Remeasurement is not a scroll: preserve a reversed or partial expansion.
        const fraction = _barState._fraction;
        const settling = _snap.running;
        _snap.stop();
        _barState._barLimit = _limit;
        _barState._barOffset = fraction * _limit;
        if (settling) _settle();
    }
    Component.onCompleted: {
        _ready = true;
        _attach();
    }
    readonly property Connections _events: Connections {
        target: root.flickable
        function onContentYChanged() { root._scroll(); }
        function onOriginYChanged() { root._scroll(); }
        function onTopMarginChanged() { root._scroll(); }
        function onBottomMarginChanged() { root._scroll(); }
        function onContentHeightChanged() { root._scroll(); }
        function onHeightChanged() { root._scroll(); }
        function onMovementStarted() { root._snap.stop(); }
        function onMovementEnded() { root._settle(); }
    }
    readonly property NumberAnimation _snap: NumberAnimation {
        target: root._barState
        property: "_barOffset"
    }
}
