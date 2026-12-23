import QtQuick

// A track range is a closed interval. Positions and ticks share one logical axis.
QtObject {
    property point trackRange: Qt.point(0, 1)
    property int steps: 0
    readonly property var tickFractions: {
        if (steps < 0) throw new Error("steps should be >= 0");
        const ticks = [];
        if (steps > 0) {
            for (let i = 0; i <= steps + 1; ++i) ticks.push(i / (steps + 1));
        }
        return ticks;
    }
    readonly property bool isDragging: _dragging
    property bool _dragging: false
    property bool _rtl: false
    property bool _ready: false
    property bool _updating: false
    readonly property real _span: trackRange.y - trackRange.x

    function _fraction(value) {
        return _span > 0 ? Math.max(0, Math.min(1, (value - trackRange.x) / _span)) : 0;
    }

    function _snap(value, low, high) {
        const bounded = Math.min(high, Math.max(low, value));
        if (steps <= 0 || trackRange.x === trackRange.y) return bounded;
        const count = steps + 1;
        const tick = Math.ceil((bounded - trackRange.x) / (trackRange.y - trackRange.x) * count - 0.5);
        const snapped = trackRange.x + (trackRange.y - trackRange.x) * (tick / count);
        return Math.min(high, Math.max(low, snapped));
    }

    function _stepDelta(large) {
        const count = steps > 0 ? steps + 1 : 100;
        const page = Math.max(1, Math.min(10, Math.floor(count / 10)));
        return _span / count * (large ? page : 1);
    }
}
