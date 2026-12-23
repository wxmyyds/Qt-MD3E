import QtQuick

SliderScale {
    property real value: 0
    property bool shouldAutoSnap: true
    readonly property real coercedValueAsFraction: _fraction(value)

    property bool _vertical: false
    property bool _reverseVertical: false
    property bool _visualFocus: false
    property real _thumbWidth: 0
    property real _thumbHeight: 0

    function _normalize() {
        if (!_ready || _updating || !shouldAutoSnap) return;
        const next = _snap(value, trackRange.x, trackRange.y);
        if (next === value) return;
        _updating = true;
        value = next;
        _updating = false;
    }

    onValueChanged: _normalize()
    onStepsChanged: _normalize()
    onTrackRangeChanged: _normalize()
    onShouldAutoSnapChanged: _normalize()
    Component.onCompleted: {
        _ready = true;
        _normalize();
    }
}
