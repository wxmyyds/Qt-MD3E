import QtQuick

QtObject {
    id: root

    property real startValue: 0
    property real endValue: 1
    property int steps: 0
    property real valueRangeStart: 0
    property real valueRangeEnd: 1

    readonly property var tickFractions: _buildTicks(steps)
    readonly property real coercedStartValueAsFraction: _calcFraction(valueRangeStart, valueRangeEnd, startValue)
    readonly property real coercedEndValueAsFraction: _calcFraction(valueRangeStart, valueRangeEnd, endValue)
    readonly property bool isDragging: _dragging

    property bool _dragging: false
    property bool _rtl: false
    property bool _startFocused: false
    property bool _endFocused: false
    property bool _startVisualFocus: false
    property bool _endVisualFocus: false
    property real _totalWidth: 0
    property real _startThumbWidth: 0
    property real _startThumbHeight: 0
    property real _endThumbWidth: 0
    property real _endThumbHeight: 0
    property real _rawOffsetStart: 0
    property real _rawOffsetEnd: 0
    property bool _ready: false
    property bool _updating: false

    function _buildTicks(count) {
        if (count < 0) throw new Error("steps should be >= 0");
        if (count === 0) return [];
        const out = [];
        for (let i = 0; i <= count + 1; ++i) out.push(i / (count + 1));
        return out;
    }

    function _calcFraction(a, b, pos) {
        const span = b - a;
        if (span === 0) return 0;
        const clamped = Math.min(Math.max(a, b), Math.max(Math.min(a, b), pos));
        return Math.min(1, Math.max(0, (clamped - a) / span));
    }

    function _snap(candidate, minVal, maxVal) {
        const clamped = Math.min(maxVal, Math.max(minVal, candidate));
        const ticks = _buildTicks(steps);
        if (ticks.length === 0) return clamped;
        const total = ticks.length - 1;
        let closest = clamped;
        let minDist = Infinity;
        for (let i = 0; i <= total; ++i) {
            const tickVal = valueRangeStart + (valueRangeEnd - valueRangeStart) * (i / total);
            const dist = Math.abs(tickVal - clamped);
            if (dist < minDist) {
                minDist = dist;
                closest = tickVal;
            }
        }
        return Math.min(maxVal, Math.max(minVal, closest));
    }

    function _minPx() {
        return Math.min(_startThumbWidth / 2, _maxPx());
    }

    function _maxPx() {
        return Math.max(_totalWidth - _endThumbWidth / 2, 0);
    }

    function _offsetToValue(offset) {
        const frac = _calcFraction(_minPx(), _maxPx(), offset);
        return valueRangeStart + (valueRangeEnd - valueRangeStart) * frac;
    }

    function _valueToOffset(val) {
        const minPx = _minPx();
        const maxPx = _maxPx();
        return minPx + (maxPx - minPx) * _calcFraction(valueRangeStart, valueRangeEnd, val);
    }

    function _syncOffsets() {
        _rawOffsetStart = _valueToOffset(startValue);
        _rawOffsetEnd = _valueToOffset(endValue);
    }

    function _updateDimensions(w) {
        _totalWidth = w;
        if (!_dragging) _syncOffsets();
    }

    function _normalizeAll() {
        const lo = Math.min(valueRangeStart, valueRangeEnd);
        const hi = Math.max(valueRangeStart, valueRangeEnd);
        const s0 = Math.min(hi, Math.max(lo, startValue));
        const e0 = Math.min(hi, Math.max(lo, endValue));
        const s = _snap(Math.min(s0, e0), lo, hi);
        const e = _snap(Math.max(s0, e0), s, hi);
        _updating = true;
        startValue = s;
        endValue = e;
        _updating = false;
        if (!_dragging) _syncOffsets();
    }

    function _pickThumb(posX) {
        const logicalX = _rtl ? _totalWidth - posX : posX;
        const dStart = Math.abs(logicalX - _valueToOffset(startValue));
        const dEnd = Math.abs(logicalX - _valueToOffset(endValue));
        if (Math.abs(dStart - dEnd) < 0.001) {
            return logicalX < _valueToOffset(startValue);
        }
        return dStart < dEnd;
    }

    function _pressAt(isStart, posX, onValueChange) {
        const logicalX = _rtl ? _totalWidth - posX : posX;
        _syncOffsets();
        if (isStart) {
            _rawOffsetStart = logicalX;
            const nextStart = _snap(_offsetToValue(logicalX), valueRangeStart, endValue);
            if (nextStart !== startValue) {
                if (typeof onValueChange === "function") onValueChange(nextStart, endValue);
                else startValue = nextStart;
            }
        } else {
            _rawOffsetEnd = logicalX;
            const nextEnd = _snap(_offsetToValue(logicalX), startValue, valueRangeEnd);
            if (nextEnd !== endValue) {
                if (typeof onValueChange === "function") onValueChange(startValue, nextEnd);
                else endValue = nextEnd;
            }
        }
    }

    function _dragBy(isStart, delta, onValueChange) {
        const signed = _rtl ? -delta : delta;
        if (isStart) {
            _rawOffsetStart += signed;
            _rawOffsetEnd = _valueToOffset(endValue);
            const clamped = Math.min(_rawOffsetEnd, Math.max(_minPx(), _rawOffsetStart));
            const nextStart = _snap(_offsetToValue(clamped), valueRangeStart, endValue);
            if (nextStart !== startValue) {
                if (typeof onValueChange === "function") onValueChange(nextStart, endValue);
                else startValue = nextStart;
            }
        } else {
            _rawOffsetEnd += signed;
            _rawOffsetStart = _valueToOffset(startValue);
            const clamped = Math.min(_maxPx(), Math.max(_rawOffsetStart, _rawOffsetEnd));
            const nextEnd = _snap(_offsetToValue(clamped), startValue, valueRangeEnd);
            if (nextEnd !== endValue) {
                if (typeof onValueChange === "function") onValueChange(startValue, nextEnd);
                else endValue = nextEnd;
            }
        }
    }

    function _stepDelta(large) {
        const span = Math.abs(valueRangeEnd - valueRangeStart);
        const actualSteps = steps > 0 ? steps + 1 : 100;
        const base = span / actualSteps;
        if (!large) return base;
        const page = Math.max(1, Math.min(10, Math.floor(actualSteps / 10)));
        return base * page;
    }

    onStartValueChanged: {
        if (!_ready || _updating) return;
        const next = _snap(startValue, valueRangeStart, endValue);
        if (next !== startValue) {
            _updating = true;
            startValue = next;
            _updating = false;
        }
        if (!_dragging) _syncOffsets();
    }

    onEndValueChanged: {
        if (!_ready || _updating) return;
        const next = _snap(endValue, startValue, valueRangeEnd);
        if (next !== endValue) {
            _updating = true;
            endValue = next;
            _updating = false;
        }
        if (!_dragging) _syncOffsets();
    }

    onStepsChanged: {
        if (steps < 0) throw new Error("steps should be >= 0");
        if (_ready) _normalizeAll();
    }

    onValueRangeStartChanged: if (_ready) _normalizeAll()
    onValueRangeEndChanged: if (_ready) _normalizeAll()

    Component.onCompleted: {
        if (steps < 0) throw new Error("steps should be >= 0");
        _ready = true;
        _normalizeAll();
    }
}
