import QtQuick
import MD3E.Theme
import MD3E.Icons

Item {
    id: root

    property SliderState sliderState: null
    property RangeSliderState rangeSliderState: null
    property bool centered: false
    property int sliderSize: SliderDefaults.XSmall
    property SliderColors colors: SliderColors {}
    property real thumbTrackGapSize: Appearance.slider.handleGap
    property real trackInsideCornerSize: Appearance.slider.innerCorner
    property real trackCornerSize: -1
    property bool drawStopIndicator: true
    property bool drawTicks: true
    property string insetIcon: ""
    property bool insetIconFilled: false

    readonly property QtObject _spec: Appearance.slider
    readonly property int _sizeIdx: Math.min(4, Math.max(0, sliderSize))
    readonly property real _trackThickness: _spec.trackHeights[_sizeIdx]
    readonly property real _outerCorner: trackCornerSize >= 0 ? trackCornerSize : _spec.trackCorners[_sizeIdx]
    readonly property bool _isRange: rangeSliderState !== null
    readonly property bool _vertical: !_isRange && !!sliderState && sliderState._vertical
    readonly property bool _reverseVertical: !_isRange && !!sliderState && sliderState._reverseVertical
    readonly property bool _rtl: _isRange ? (!!rangeSliderState && rangeSliderState._rtl) : (!!sliderState && sliderState._rtl)
    readonly property var _ticks: _isRange ? (rangeSliderState ? rangeSliderState.tickFractions : []) : (sliderState ? sliderState.tickFractions : [])
    readonly property real _startFrac: _isRange ? (rangeSliderState ? rangeSliderState.coercedStartValueAsFraction : 0) : 0
    readonly property real _endFrac: _isRange ? (rangeSliderState ? rangeSliderState.coercedEndValueAsFraction : 1) : (sliderState ? sliderState.coercedValueAsFraction : 0)
    readonly property real _thumbSpanStart: _isRange
        ? (rangeSliderState ? rangeSliderState._startThumbWidth : _spec.handleWidth)
        : (sliderState ? (_vertical ? sliderState._thumbHeight : sliderState._thumbWidth) : _spec.handleWidth)
    readonly property real _thumbSpanEnd: _isRange
        ? (rangeSliderState ? rangeSliderState._endThumbWidth : _spec.handleWidth)
        : (sliderState ? (_vertical ? sliderState._thumbHeight : sliderState._thumbWidth) : _spec.handleWidth)
    readonly property bool _allowInsetIcon: !_isRange && !centered && insetIcon.length > 0 && _spec.iconSizes[_sizeIdx] > 0

    implicitWidth: _vertical ? _trackThickness : _spec.defaultLength
    implicitHeight: _vertical ? _spec.defaultLength : _trackThickness

    readonly property real _axisLen: _vertical ? height : width
    readonly property real _crossLen: _vertical ? width : height
    readonly property real _corner: Math.min(_outerCorner, _crossLen / 2)
    readonly property real _innerCorner: Math.min(trackInsideCornerSize, _crossLen / 2)

    SliderGeometry { id: geom }
    readonly property real _startPos: geom.fractionPosition(_axisLen, _corner, _ticks, _startFrac)
    readonly property real _endPos: geom.fractionPosition(_axisLen, _corner, _ticks, _endFrac)
    readonly property real _centerPos: _axisLen / 2
    readonly property real _startFocusPad: _isRange && !!rangeSliderState && rangeSliderState._startVisualFocus
        ? (_spec.focusGap - _spec.handleGap) : 0
    readonly property real _endFocusPad: _isRange
        ? (!!rangeSliderState && rangeSliderState._endVisualFocus ? (_spec.focusGap - _spec.handleGap) : 0)
        : (!!sliderState && sliderState._visualFocus ? (_spec.focusGap - _spec.handleGap) : 0)
    readonly property real _startGap: thumbTrackGapSize > 0 ? (_thumbSpanStart / 2 + thumbTrackGapSize + _startFocusPad) : 0
    readonly property real _endGap: thumbTrackGapSize > 0 ? (_thumbSpanEnd / 2 + thumbTrackGapSize + _endFocusPad) : 0

    // Compute segment intervals in logical [0.._axisLen] coordinates.
    readonly property var _segments: {
        const len = _axisLen;
        const c = _corner;
        const ic = _innerCorner;
        const hasTicks = _ticks.length > 0;
        const out = { leadInactive: null, active: null, trailInactive: null, stops: [] };
        if (len <= 0 || _crossLen <= 0) return out;

        if (_isRange) {
            const leadEnd = _startPos - _startGap;
            if (leadEnd > (hasTicks ? c : 0)) {
                out.leadInactive = { start: 0, end: leadEnd, rStart: c, rEnd: ic };
            }
            const actStart = _startPos + _startGap;
            const actEnd = _endPos - _endGap;
            if (actEnd - actStart > (hasTicks ? ic : 0)) {
                out.active = { start: actStart, end: actEnd, rStart: ic, rEnd: ic };
            }
            const trailStart = _endPos + _endGap;
            if (len - trailStart > (hasTicks ? c : 0)) {
                out.trailInactive = { start: trailStart, end: len, rStart: ic, rEnd: c };
            }
        } else if (centered) {
            const leadCut = Math.min(_endPos - _endGap, _centerPos);
            if (leadCut > (hasTicks ? c : 0)) {
                out.leadInactive = { start: 0, end: leadCut, rStart: c, rEnd: ic };
            }
            const trailCut = Math.max(_endPos + _endGap, _centerPos);
            if (len - trailCut > (hasTicks ? c : 0)) {
                out.trailInactive = { start: trailCut, end: len, rStart: ic, rEnd: c };
            }
            const actStart = _endPos < _centerPos ? _endPos + _endGap : _centerPos;
            const actEnd = _endPos > _centerPos ? _endPos - _endGap : _centerPos;
            if (actEnd - actStart > 0.5) {
                out.active = { start: actStart, end: actEnd, rStart: ic, rEnd: ic };
            }
        } else {
            const actEnd = _endPos - _endGap;
            if (actEnd > c) {
                out.active = { start: 0, end: actEnd, rStart: c, rEnd: ic };
            }
            const trailStart = _endPos + _endGap;
            if (len - trailStart > c) {
                out.trailInactive = { start: trailStart, end: len, rStart: ic, rEnd: c };
            }
        }
        if (drawStopIndicator) {
            const radius = _spec.stopSize / 2;
            const inset = Math.max(c, _spec.stopInset + radius);
            if (out.leadInactive && out.leadInactive.end >= inset + radius)
                out.stops.push({ pos: inset });
            if (out.trailInactive && len - out.trailInactive.start >= inset + radius)
                out.stops.push({ pos: len - inset });
        }
        return out;
    }

    // Inset icon placement (M/L/XL standard slider only).
    readonly property real _iconSize: _spec.iconSizes[_sizeIdx]
    readonly property real _iconPad: _spec.iconPaddings[_sizeIdx]
    readonly property real _iconNeed: _iconSize + 2 * _iconPad
    readonly property bool _iconOnActive: _allowInsetIcon && !!_segments.active
        && (_segments.active.end - _segments.active.start) >= _iconNeed
    readonly property bool _iconOnInactive: _allowInsetIcon && !_iconOnActive && !!_segments.trailInactive
        && (_segments.trailInactive.end - _segments.trailInactive.start) >= _iconNeed

    Canvas {
        id: canvas
        objectName: "sliderTrackCanvas"
        anchors.fill: parent
        antialiasing: true
        renderStrategy: Canvas.Cooperative

        function repaint() { requestPaint(); }

        onWidthChanged: repaint()
        onHeightChanged: repaint()

        Connections {
            target: root
            function on_SegmentsChanged() { canvas.repaint(); }
            function on_IconOnActiveChanged() { canvas.repaint(); }
            function on_IconOnInactiveChanged() { canvas.repaint(); }
            function onEnabledChanged() { canvas.repaint(); }
            function on_RtlChanged() { canvas.repaint(); }
            function on_VerticalChanged() { canvas.repaint(); }
            function on_ReverseVerticalChanged() { canvas.repaint(); }
            function onDrawStopIndicatorChanged() { canvas.repaint(); }
            function onDrawTicksChanged() { canvas.repaint(); }
            function onColorsChanged() { canvas.repaint(); }
        }
        Connections {
            target: root._spec
            function onStopSizeChanged() { canvas.repaint(); }
        }
        Connections {
            target: root.colors
            function onActiveTrackColorChanged() { canvas.repaint(); }
            function onInactiveTrackColorChanged() { canvas.repaint(); }
            function onActiveTickColorChanged() { canvas.repaint(); }
            function onInactiveTickColorChanged() { canvas.repaint(); }
            function onDisabledActiveTrackColorChanged() { canvas.repaint(); }
            function onDisabledInactiveTrackColorChanged() { canvas.repaint(); }
            function onDisabledActiveTickColorChanged() { canvas.repaint(); }
            function onDisabledInactiveTickColorChanged() { canvas.repaint(); }
        }

        function drawRoundedRect(ctx, x, y, w, h, rtl, rtr, rbr, rbl) {
            if (w <= 0 || h <= 0) return;
            const maxR = Math.min(w, h) / 2;
            const tl = Math.min(maxR, Math.max(0, rtl));
            const tr = Math.min(maxR, Math.max(0, rtr));
            const br = Math.min(maxR, Math.max(0, rbr));
            const bl = Math.min(maxR, Math.max(0, rbl));
            ctx.beginPath();
            ctx.moveTo(x + tl, y);
            ctx.lineTo(x + w - tr, y);
            if (tr > 0) ctx.arcTo(x + w, y, x + w, y + tr, tr);
            ctx.lineTo(x + w, y + h - br);
            if (br > 0) ctx.arcTo(x + w, y + h, x + w - br, y + h, br);
            ctx.lineTo(x + bl, y + h);
            if (bl > 0) ctx.arcTo(x, y + h, x, y + h - bl, bl);
            ctx.lineTo(x, y + tl);
            if (tl > 0) ctx.arcTo(x, y, x + tl, y, tl);
            ctx.closePath();
            ctx.fill();
        }

        function drawSegment(ctx, seg, fillColor) {
            if (!seg) return;
            const span = seg.end - seg.start;
            if (span <= 0.5) return;
            ctx.fillStyle = fillColor;
            if (root._vertical) {
                const y0 = root._reverseVertical ? (height - seg.end) : seg.start;
                const rTop = root._reverseVertical ? seg.rEnd : seg.rStart;
                const rBot = root._reverseVertical ? seg.rStart : seg.rEnd;
                drawRoundedRect(ctx, 0, y0, width, span, rTop, rTop, rBot, rBot);
            } else {
                const x0 = root._rtl ? (width - seg.end) : seg.start;
                const rLeft = root._rtl ? seg.rEnd : seg.rStart;
                const rRight = root._rtl ? seg.rStart : seg.rEnd;
                drawRoundedRect(ctx, x0, 0, span, height, rLeft, rRight, rRight, rLeft);
            }
        }

        function drawDot(ctx, logicalPos, fillColor, size) {
            const r = size / 2;
            let cx, cy;
            if (root._vertical) {
                cx = width / 2;
                cy = root._reverseVertical ? (height - logicalPos) : logicalPos;
            } else {
                cx = root._rtl ? (width - logicalPos) : logicalPos;
                cy = height / 2;
            }
            ctx.fillStyle = fillColor;
            ctx.beginPath();
            ctx.arc(cx, cy, r, 0, Math.PI * 2);
            ctx.closePath();
            ctx.fill();
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            const segs = root._segments;
            const activeColor = root.colors.resolvedTrackColor(root.enabled, true);
            const inactiveColor = root.colors.resolvedTrackColor(root.enabled, false);
            const activeTickColor = root.colors.resolvedTickColor(root.enabled, true);
            const inactiveTickColor = root.colors.resolvedTickColor(root.enabled, false);

            drawSegment(ctx, segs.leadInactive, inactiveColor);
            drawSegment(ctx, segs.trailInactive, inactiveColor);
            drawSegment(ctx, segs.active, activeColor);

            // End stop indicators use active track color per Compose SliderDefaults.Track.
            const stopSize = root._spec.stopSize;
            for (let i = 0; i < segs.stops.length; ++i) {
                const st = segs.stops[i];
                drawDot(ctx, st.pos, activeColor, stopSize);
            }

            // Discrete tick marks.
            if (root.drawTicks && root._ticks.length > 0) {
                const pad = root._axisLen > 2 * root._corner ? root._corner : 0;
                const usable = root._axisLen - 2 * pad;
                for (let i = 0; i < root._ticks.length; ++i) {
                    const frac = root._ticks[i];
                    const pos = pad + usable * frac;
                    // Skip dots hidden inside thumb gap.
                    if (root._isRange) {
                        if (Math.abs(pos - root._startPos) < root._startGap + stopSize / 2) continue;
                        if (Math.abs(pos - root._endPos) < root._endGap + stopSize / 2) continue;
                    } else {
                        if (Math.abs(pos - root._endPos) < root._endGap + stopSize / 2) continue;
                    }
                    let overlapsStop = false;
                    for (let s = 0; s < segs.stops.length; ++s) {
                        if (Math.abs(pos - segs.stops[s].pos) < stopSize) { overlapsStop = true; break; }
                    }
                    if (overlapsStop) continue;
                    const isActive = segs.active && pos >= segs.active.start && pos <= segs.active.end;
                    if (!isActive && !(segs.leadInactive && pos <= segs.leadInactive.end)
                            && !(segs.trailInactive && pos >= segs.trailInactive.start)) continue;
                    if (root._iconOnActive || root._iconOnInactive) {
                        const center = root._iconOnActive
                            ? segs.active.end - root._iconPad - root._iconSize / 2
                            : segs.trailInactive.start + root._iconPad + root._iconSize / 2;
                        if (Math.abs(pos - center) < (root._iconSize + stopSize) / 2) continue;
                    }
                    drawDot(ctx, pos, isActive ? activeTickColor : inactiveTickColor, stopSize);
                }
            }
        }
    }

    MaterialSymbol {
        id: insetSymbol
        objectName: "sliderInsetIcon"
        visible: root._iconOnActive || root._iconOnInactive
        text: root.insetIcon
        iconSize: root._iconSize
        fill: root.insetIconFilled ? 1 : 0
        color: root._iconOnActive
            ? root.colors.resolvedTickColor(root.enabled, true)
            : root.colors.resolvedTickColor(root.enabled, false)
        x: {
            if (root._vertical) return (root.width - width) / 2;
            const seg = root._iconOnActive ? root._segments.active : root._segments.trailInactive;
            if (!seg) return 0;
            const logical = root._iconOnActive
                ? (seg.end - root._iconPad - width)
                : (seg.start + root._iconPad);
            return root._rtl ? (root.width - logical - width) : logical;
        }
        y: {
            if (!root._vertical) return (root.height - height) / 2;
            const seg = root._iconOnActive ? root._segments.active : root._segments.trailInactive;
            if (!seg) return 0;
            const logical = root._iconOnActive
                ? (seg.end - root._iconPad - height)
                : (seg.start + root._iconPad);
            return root._reverseVertical ? (root.height - logical - height) : logical;
        }
    }
}
