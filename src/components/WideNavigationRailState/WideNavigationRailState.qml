import QtQuick
import MD3E.Theme

QtObject {
    id: root

    property int initialValue: WideNavigationRailValue.Collapsed
    property int currentValue: initialValue
    property int targetValue: initialValue
    readonly property bool isAnimating: _anim.running
    property real _progress: initialValue === WideNavigationRailValue.Expanded ? 1 : 0

    property bool _ready: false
    Component.onCompleted: {
        currentValue = initialValue;
        targetValue = initialValue;
        _progress = initialValue === WideNavigationRailValue.Expanded ? 1 : 0;
        _ready = true;
    }

    function expand() {
        targetValue = WideNavigationRailValue.Expanded;
        _animateTo(1);
    }
    function collapse() {
        targetValue = WideNavigationRailValue.Collapsed;
        _animateTo(0);
    }
    function toggle() {
        if (targetValue === WideNavigationRailValue.Expanded) collapse();
        else expand();
    }
    function snapTo(value) {
        _anim.stop();
        targetValue = value;
        currentValue = value;
        _progress = value === WideNavigationRailValue.Expanded ? 1 : 0;
    }

    function _animateTo(goal) {
        _anim.stop();
        if (Math.abs(_progress - goal) < 0.001) {
            _progress = goal;
            currentValue = targetValue;
            return;
        }
        _anim.from = _progress;
        _anim.to = goal;
        _anim.start();
    }

    readonly property NumberAnimation _anim: NumberAnimation {
        target: root
        property: "_progress"
        duration: Appearance.defaultSpatial.duration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Appearance.defaultSpatial.curve
        onFinished: root.currentValue = root.targetValue
    }
}
