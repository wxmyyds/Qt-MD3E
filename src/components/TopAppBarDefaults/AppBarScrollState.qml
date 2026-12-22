import QtQuick

QtObject {
    property real _initialLimit: -Number.MAX_VALUE
    property real _initialOffset: 0
    property real initialContentOffset: 0
    property real contentOffset: initialContentOffset
    property real _barLimit: Math.min(0, _initialLimit)
    property real _barOffset: Math.max(_barLimit, Math.min(0, _initialOffset))
    readonly property real _fraction: _barLimit < 0 ? _barOffset / _barLimit : 0
    readonly property real _overlap: _barLimit < 0 ? Math.min(1, Math.abs(contentOffset) / -_barLimit) : 0

    function _clamp() {
        const value = Math.max(_barLimit, Math.min(0, _barOffset));
        if (value !== _barOffset) _barOffset = value;
    }
    on_BarLimitChanged: {
        if (_barLimit > 0) _barLimit = 0;
        _clamp();
    }
    on_BarOffsetChanged: _clamp()
}
