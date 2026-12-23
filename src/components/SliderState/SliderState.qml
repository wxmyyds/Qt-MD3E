import QtQuick

QtObject {
    id: root

    property real value: 0
    property int steps: 0
    property real valueRangeStart: 0
    property real valueRangeEnd: 1
    property bool shouldAutoSnap: true

    readonly property var tickFractions: _buildTicks(steps)
    readonly property real coercedValueAsFraction: _calcFraction(valueRangeStart, valueRangeEnd, value)
    readonly property bool isDragging: _dragging

    property bool _dragging: false
    property bool _vertical: false
    property bool _reverseVertical: false
    property bool _rtl: false
    property bool _focused: false
    property bool _visualFocus: false
    property real _totalWidth: 0
    property real _totalHeight: 0
    property real _thumbWidth: 0
    property real _thumbHeight: 0
    property real _rawOffset: 0
    property real _pressOffset: 0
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

    function _snapValue(candidate) {
        const lo = Math.min(valueRangeStart, valueRangeEnd);
        const hi = Math.max(valueRangeStart, valueRangeEnd);
        const clamped = Math.min(hi, Math.max(lo, candidate));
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
        return closest;
    }

    function _normalizeValue(candidate) {
        return shouldAutoSnap ? _snapValue(candidate) : candidate;
    }

    function _minPx() {
        const half = (_vertical ? _thumbHeight : _thumbWidth) / 2;
        return Math.min(half, _maxPx());
    }

    function _maxPx() {
        const span = _vertical ? _totalHeight : _totalWidth;
        const half = (_vertical ? _thumbHeight : _thumbWidth) / 2;
        return Math.max(span - half, 0);
    }

    function _offsetToValue(offset) {
        const minPx = _minPx();
        const maxPx = _maxPx();
        const frac = _calcFraction(minPx, maxPx, offset);
        return valueRangeStart + (valueRangeEnd - valueRangeStart) * frac;
    }

    function _valueToOffset(val) {
        const minPx = _minPx();
        const maxPx = _maxPx();
        return minPx + (maxPx - minPx) * _calcFraction(valueRangeStart, valueRangeEnd, val);
    }

    function _syncRawOffset() {
        _rawOffset = _valueToOffset(value);
    }

    function _updateDimensions(w, h) {
        _totalWidth = w;
        _totalHeight = h;
        if (!_dragging) _syncRawOffset();
    }

    function _pressAt(posX, posY, onValueChange) {
        const to = _vertical
            ? (_reverseVertical ? _totalHeight - posY : posY)
            : (_rtl ? _totalWidth - posX : posX);
        _rawOffset = to;
        _pressOffset = 0;
        const next = _snapValue(_offsetToValue(to));
        if (next !== value) {
            if (typeof onValueChange === "function") onValueChange(next);
            else value = next;
        }
    }

    function _dragBy(delta, onValueChange) {
        const reverse = (_vertical && _reverseVertical) || (!_vertical && _rtl);
        const signed = reverse ? -delta : delta;
        _rawOffset += signed + _pressOffset;
        _pressOffset = 0;
        const clamped = Math.min(_maxPx(), Math.max(_minPx(), _rawOffset));
        const next = _snapValue(_offsetToValue(clamped));
        if (next !== value) {
            if (typeof onValueChange === "function") onValueChange(next);
            else value = next;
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

    onValueChanged: {
        if (!_ready || _updating) return;
        const next = _normalizeValue(value);
        if (next !== value) {
            _updating = true;
            value = next;
            _updating = false;
        }
        if (!_dragging) _syncRawOffset();
    }

    onStepsChanged: {
        if (steps < 0) throw new Error("steps should be >= 0");
        if (_ready) {
            const next = _normalizeValue(value);
            if (next !== value) {
                _updating = true;
                value = next;
                _updating = false;
            }
            if (!_dragging) _syncRawOffset();
        }
    }

    onValueRangeStartChanged: if (_ready) onValueChanged()
    onValueRangeEndChanged: if (_ready) onValueChanged()

    Component.onCompleted: {
        if (steps < 0) throw new Error("steps should be >= 0");
        _ready = true;
        const next = _normalizeValue(value);
        if (next !== value) {
            _updating = true;
            value = next;
            _updating = false;
        }
        _syncRawOffset();
    }
}
