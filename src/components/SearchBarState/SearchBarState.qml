import QtQuick
import MD3E.Theme

QtObject {
    id: root
    enum SearchBarValue { Collapsed, Expanded }
    property int initialValue: SearchBarState.Collapsed
    property QtObject animationSpecForExpand: Appearance.search.motion
    property QtObject animationSpecForCollapse: Appearance.search.motion
    readonly property real progress: Math.max(0, Math.min(1, _position))
    readonly property bool isAnimating: _motion.running
    readonly property int currentValue: progress <= 0.02 ? SearchBarState.Collapsed : SearchBarState.Expanded
    readonly property int targetValue: _target === 1 ? SearchBarState.Expanded : SearchBarState.Collapsed

    property Item _bar
    property real _position: 0
    property real _target: 0
    readonly property bool _present: _target > 0 || _position > 0 || isAnimating
    signal _focusResults()
    function animateToExpanded() { _animate(1, animationSpecForExpand); }
    function animateToCollapsed() { _animate(0, animationSpecForCollapse); }
    function snapTo(fraction) {
        _motion.stop();
        _target = Math.max(0, Math.min(1, fraction));
        _position = _target;
    }
    function _animate(to, spec) {
        if (_target === to && (isAnimating || _position === to)) return;
        _motion.stop();
        _target = to;
        _motion.to = to;
        _motion.duration = spec.duration;
        _motion.easing.type = spec.type;
        _motion.easing.bezierCurve = spec.bezierCurve;
        _motion.start();
    }
    readonly property NumberAnimation _motion: NumberAnimation {
        target: root; property: "_position"
    }
    Component.onCompleted: snapTo(initialValue === SearchBarState.Expanded ? 1 : 0)
}
