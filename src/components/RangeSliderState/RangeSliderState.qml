import QtQuick

SliderScale {
    id: root
    property real startValue: 0
    property real endValue: 1
    property alias activeRangeStart: root.startValue
    property alias activeRangeEnd: root.endValue
    readonly property real coercedStartValueAsFraction: _fraction(startValue)
    readonly property real coercedEndValueAsFraction: _fraction(endValue)

    property bool _startVisualFocus: false
    property bool _endVisualFocus: false
    property real _startThumbWidth: 0
    property real _endThumbWidth: 0

    function _normalize() {
        if (!_ready || _updating) return;
        const lo = _snap(Math.min(startValue, endValue), trackRange.x, trackRange.y);
        const hi = _snap(Math.max(startValue, endValue), lo, trackRange.y);
        _updating = true;
        if (lo !== startValue) startValue = lo;
        if (hi !== endValue) endValue = hi;
        _updating = false;
    }

    onStartValueChanged: {
        if (!_ready || _updating) return;
        const next = _snap(startValue, trackRange.x, endValue);
        if (next !== startValue) startValue = next;
    }
    onEndValueChanged: {
        if (!_ready || _updating) return;
        const next = _snap(endValue, startValue, trackRange.y);
        if (next !== endValue) endValue = next;
    }
    onStepsChanged: _normalize()
    onTrackRangeChanged: _normalize()
    Component.onCompleted: {
        _ready = true;
        _normalize();
    }
}
