import QtQuick
import MD3E.Theme

Item {
    id: root
    property string variant: "linear"
    property bool wavy: false
    property real progress: 0
    property bool running: true
    property int showDelay: 0
    property bool trackVisible: true
    property bool stopIndicatorVisible: true

    property real activeThickness: spec.activeThickness
    property real trackThickness: spec.trackThickness
    property real gapSize: spec.gapSize
    property real stopIndicatorSize: spec.stopSize
    property real waveAmplitude: isCircular ? spec.circularWaveAmplitude : spec.linearWaveAmplitude
    property real wavelength: isCircular
        ? Math.max(spec.circularWavelength, activeThickness * 3)
        : (_playingIndeterminate
            ? Math.max(spec.linearIndeterminateWavelength, activeThickness * 3.5)
            : spec.linearWavelength)
    property real waveSpeed: wavelength

    property color indicatorColor: spec.indicatorColor
    property color trackColor: spec.trackColor
    property color stopIndicatorColor: indicatorColor

    readonly property QtObject spec: Appearance.progressIndicator
    readonly property ProgressMath math: ProgressMath {}
    readonly property bool isCircular: variant === "circular"
    readonly property bool determinate: Number.isFinite(progress)
    readonly property real clampedProgress: determinate ? Math.max(0, Math.min(1, progress)) : 0
    readonly property bool _playingIndeterminate: !determinate || _handoffStage === 1
    readonly property real _displayedProgress: _handoffStage === 2 ? clampedProgress * _handoffFraction : clampedProgress
    readonly property real maxStroke: Math.max(activeThickness, trackVisible ? trackThickness : 0)
    readonly property real _circularNominalSize: {
        const strokeDelta = Math.max(0, maxStroke - spec.activeThickness);
        const centerDiameter = wavy
            ? spec.circularWavyBaseDiameter
            : (spec.circularBaseDiameter + strokeDelta);
        return Math.max(
            spec.minimumCircularSize,
            centerDiameter + maxStroke + (wavy ? 2 * waveAmplitude : 0)
        );
    }
    readonly property bool valid: (variant === "linear" || variant === "circular")
        && (determinate || Number.isNaN(progress))
        && Number.isInteger(showDelay) && showDelay >= 0
        && Number.isFinite(activeThickness) && activeThickness > 0
        && Number.isFinite(trackThickness) && trackThickness >= 0
        && Number.isFinite(gapSize) && gapSize >= 0
        && Number.isFinite(stopIndicatorSize) && stopIndicatorSize >= 0
        && Number.isFinite(waveAmplitude) && waveAmplitude >= 0
        && Number.isFinite(wavelength) && wavelength > 0
        && Number.isFinite(waveSpeed) && waveSpeed >= 0
    readonly property bool active: valid && (determinate || _handoffStage > 0 || (running && !_waiting))

    readonly property real value: determinate ? Math.round(clampedProgress * 100) : 0
    readonly property real minimumValue: 0
    readonly property real maximumValue: 100

    property bool _ready: false
    property bool _waiting: false
    property real _cycleMs: 0
    property real _wavePhase: 0
    property real _ampCurrent: 0
    property real _ampFrom: 0
    property real _ampTarget: 0
    property real _ampElapsed: 0

    // Handoff state when transitioning from indeterminate (NaN) -> determinate (0..1):
    // 0 = none, 1 = linear exit ramp, 2 = determinate settle/fill
    property int _handoffStage: 0
    property real _handoffElapsed: 0
    property real _handoffDuration: 500
    property bool _drawSecondLine: true
    property real _handoffFraction: 1
    property real _handoffStartSweep: 0
    property real _handoffStartRotation: 0

    readonly property real _targetAmpFactor: {
        if (!wavy || waveAmplitude <= 0) return 0;
        if (_playingIndeterminate) return 1;
        const p = _displayedProgress;
        return (p <= 0.10 || p >= 0.95) ? 0 : 1;
    }

    function computeTargetAmplitude() {
        if (!wavy || waveAmplitude <= 0) return 0;
        if (!determinate || _handoffStage === 1) return 1;
        const p = _handoffStage === 2 ? clampedProgress * _handoffFraction : clampedProgress;
        return (p <= 0.10 || p >= 0.95) ? 0 : 1;
    }
    readonly property bool _animating: active && visible && width > 0 && height > 0 && (
        (!determinate && running)
        || _handoffStage > 0
        || Math.abs(_ampCurrent - _targetAmpFactor) > 1e-3
        || (_ampCurrent > 1e-3 && waveSpeed > 0 && (determinate || running))
    )

    implicitWidth: isCircular ? _circularNominalSize : spec.linearDefaultWidth
    implicitHeight: isCircular
        ? _circularNominalSize
        : maxStroke + (wavy ? 2 * waveAmplitude : 0)
    visible: valid
    Accessible.role: Accessible.ProgressBar
    Accessible.ignored: !active

    function syncDelay() {
        delayTimer.stop();
        if (!valid || determinate || !running) {
            _waiting = false;
        } else if (showDelay > 0 && visible) {
            _waiting = true;
            delayTimer.interval = showDelay;
            delayTimer.start();
        } else {
            _waiting = false;
        }
    }

    function syncAmplitude(immediate) {
        const target = computeTargetAmplitude();
        if (immediate || !_ready) {
            _ampCurrent = target;
            _ampFrom = target;
            _ampTarget = target;
            _ampElapsed = spec.amplitudeDuration;
            return;
        }
        if (Math.abs(_ampTarget - target) > 1e-4) {
            _ampFrom = _ampCurrent;
            _ampTarget = target;
            _ampElapsed = 0;
        }
    }

    function resetMotion() {
        _cycleMs = 0;
        _wavePhase = 0;
        _handoffStage = 0;
        _handoffElapsed = 0;
        _handoffFraction = 1;
        _drawSecondLine = true;
        syncAmplitude(true);
    }

    function startHandoff() {
        if (isCircular) {
            const st = math.circularIndeterminateState(_cycleMs);
            _handoffStartSweep = st.sweep;
            const rot = st.rotation % 360;
            _handoffStartRotation = rot === 0 ? 360 : rot;
            const rem = (360 - _handoffStartRotation) / 360;
            _handoffDuration = 300 + 300 * rem;
            _handoffStage = 2;
            _handoffElapsed = 0;
            _handoffFraction = 0;
            syncAmplitude(false);
        } else {
            _drawSecondLine = _cycleMs > 650;
            const exitEnd = _drawSecondLine ? 1750 : 1250;
            if (_cycleMs < exitEnd) {
                _handoffStage = 1;
                _handoffElapsed = 0;
            } else {
                _handoffStage = 2;
                _handoffElapsed = 0;
                _handoffFraction = 0;
                _handoffDuration = Math.max(1, spec.progressDuration);
                syncAmplitude(true);
            }
        }
    }

    function advance(ms) {
        if (!(ms > 0) || !valid) return;

        // 1. Indeterminate cycle & indeterminate->determinate handoff
        if (!determinate) {
            _handoffStage = 0;
            _handoffFraction = 1;
            const period = isCircular ? spec.circularCycleDuration : spec.linearCycleDuration;
            _cycleMs = (_cycleMs + ms) % Math.max(1, period);
        } else if (_handoffStage === 1) {
            _handoffElapsed += ms;
            const speed = Math.min(2.5, 1 + 1.5 * Math.min(1, _handoffElapsed / 150));
            _cycleMs += ms * speed;
            const exitEnd = _drawSecondLine ? 1750 : 1250;
            if (_cycleMs >= exitEnd) {
                _cycleMs = 0;
                _handoffStage = 2;
                _handoffElapsed = 0;
                _handoffFraction = 0;
                _handoffDuration = Math.max(1, spec.progressDuration);
                syncAmplitude(true); // Snaps to 0 smoothly while displayed progress is 0%
            }
        } else if (_handoffStage === 2) {
            _handoffElapsed += ms;
            const t = Math.min(1, _handoffElapsed / Math.max(1, _handoffDuration));
            _handoffFraction = isCircular ? math.emphasizedDecel(t) : t;
            if (t >= 1) {
                _handoffStage = 0;
                _handoffFraction = 1;
            }
            syncAmplitude(false);
        }

        // 2. Wave phase offset (1 wavelength per second by default)
        if (_ampCurrent > 1e-3 && waveSpeed > 0 && wavelength > 0) {
            _wavePhase = (_wavePhase + (ms / 1000) * (waveSpeed / wavelength)) % 1;
        }

        // 3. Amplitude smooth transition (500ms)
        const ampDur = Math.max(1, spec.amplitudeDuration);
        if (Math.abs(_ampCurrent - _ampTarget) > 1e-4) {
            _ampElapsed = Math.min(ampDur, _ampElapsed + ms);
            const t = _ampElapsed / ampDur;
            const eased = _ampTarget > _ampFrom ? math.standard(t) : math.emphasizedAccel(t);
            _ampCurrent = _ampFrom + (_ampTarget - _ampFrom) * eased;
            if (t >= 1) _ampCurrent = _ampTarget;
        }

        canvas.requestPaint();
    }

    Component.onCompleted: {
        _ready = true;
        syncAmplitude(true);
        syncDelay();
    }

    onVariantChanged: {
        resetMotion();
        syncDelay();
        canvas.requestPaint();
    }
    onWavyChanged: {
        syncAmplitude(false);
        canvas.requestPaint();
    }
    onDeterminateChanged: {
        if (!_ready) return;
        if (determinate) {
            if (running && !_waiting) {
                startHandoff();
            } else {
                resetMotion();
            }
            syncDelay();
        } else {
            _handoffStage = 0;
            _handoffFraction = 1;
            _cycleMs = 0;
            _drawSecondLine = true;
            syncDelay();
            syncAmplitude(false);
        }
        canvas.requestPaint();
    }
    onClampedProgressChanged: {
        syncAmplitude(false);
        canvas.requestPaint();
    }
    onRunningChanged: {
        if (!determinate) {
            resetMotion();
            syncDelay();
        }
        canvas.requestPaint();
    }
    onShowDelayChanged: syncDelay()
    onVisibleChanged: {
        syncDelay();
        if (visible && active) canvas.requestPaint();
    }
    onActiveChanged: {
        if (active) canvas.requestPaint();
    }
    onTrackVisibleChanged: canvas.requestPaint()
    onStopIndicatorVisibleChanged: canvas.requestPaint()
    onActiveThicknessChanged: canvas.requestPaint()
    onTrackThicknessChanged: canvas.requestPaint()
    onGapSizeChanged: canvas.requestPaint()
    onStopIndicatorSizeChanged: canvas.requestPaint()
    onWaveAmplitudeChanged: { syncAmplitude(false); canvas.requestPaint(); }
    onWavelengthChanged: canvas.requestPaint()
    onIndicatorColorChanged: canvas.requestPaint()
    onTrackColorChanged: canvas.requestPaint()
    onStopIndicatorColorChanged: canvas.requestPaint()

    Connections {
        target: root.spec
        function onCircularBaseDiameterChanged() { canvas.requestPaint(); }
        function onCircularWavyBaseDiameterChanged() { canvas.requestPaint(); }
    }

    Timer {
        id: delayTimer
        repeat: false
        onTriggered: {
            root._waiting = false;
            root.syncAmplitude(true);
        }
    }

    FrameAnimation {
        id: frameLoop
        running: root._animating
        onTriggered: root.advance(frameTime * 1000)
    }

    Canvas {
        id: canvas
        objectName: "progressCanvas"
        readonly property bool mirrored: root.LayoutMirroring.enabled
        anchors.fill: parent
        visible: root.active && width > 0 && height > 0
        antialiasing: true
        renderStrategy: Canvas.Cooperative

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onMirroredChanged: requestPaint()

        function strokeLinearWave(ctx, x0, x1, cy, ampPx, wl, phaseShift) {
            if (x1 < x0) return;
            if (x1 - x0 < 0.05) {
                ctx.beginPath();
                ctx.moveTo(x0, cy);
                ctx.lineTo(x0 + 0.01, cy);
                ctx.stroke();
                return;
            }
            if (ampPx <= 0.05) {
                ctx.beginPath();
                ctx.moveTo(x0, cy);
                ctx.lineTo(x1, cy);
                ctx.stroke();
                return;
            }
            const step = Math.max(0.75, Math.min(1.5, wl / 24));
            const k = (2 * Math.PI) / wl;
            ctx.beginPath();
            for (let x = x0; ; x += step) {
                const px = x > x1 ? x1 : x;
                const py = cy + ampPx * Math.sin(k * (px + phaseShift));
                if (px === x0) ctx.moveTo(px, py);
                else ctx.lineTo(px, py);
                if (px >= x1) break;
            }
            ctx.stroke();
        }

        function paintLinear(ctx) {
            const w = width;
            const h = height;
            if (w <= 0 || h <= 0) return;
            const cy = h * 0.5;
            const actStroke = Math.min(h, root.activeThickness);
            const trkStroke = Math.min(h, root.trackThickness);
            const actCap = actStroke * 0.5;
            const trkCap = trkStroke * 0.5;
            const cap = Math.max(actCap, root.trackVisible ? trkCap : 0);
            if (w <= cap * 2) return;

            const maxAmp = Math.max(0, (h - actStroke) * 0.5);
            const ampPx = Math.min(maxAmp, root.waveAmplitude) * root._ampCurrent;
            const wl = Math.max(4, root.wavelength);
            const phaseShift = root._wavePhase * wl;
            const isIndet = root._playingIndeterminate;

            ctx.save();
            if (mirrored) {
                ctx.translate(w, 0);
                ctx.scale(-1, 1);
            }
            ctx.lineCap = "round";
            ctx.lineJoin = "round";

            if (isIndet) {
                const f = root.math.linearIndeterminateFractions(root._cycleMs, root._drawSecondLine);
                // Active segments only become visible once their head reaches at least cap, avoiding 0% dot overlap.
                const raw = [];
                if (f[1] > f[0] && f[1] * w >= actCap) raw.push([f[0], f[1]]);
                if (f[3] > f[2] && f[3] * w >= actCap) raw.push([f[2], f[3]]);

                const bars = raw.map(seg => [
                    Math.max(actCap, Math.min(w - actCap, seg[0] * w)),
                    Math.max(actCap, Math.min(w - actCap, seg[1] * w)),
                    seg[0] * w,
                    seg[1] * w
                ]);

                if (root.trackVisible && trkStroke > 0) {
                    ctx.strokeStyle = root.trackColor;
                    ctx.lineWidth = trkStroke;
                    let cursor = w - trkCap;
                    for (let i = 0; i < bars.length; ++i) {
                        const x0 = bars[i][0];
                        const x1 = bars[i][1];
                        const rawTail = bars[i][2];
                        const rawHead = bars[i][3];
                        const rightGap = rawHead >= w - actCap ? w + 1 : x1 + actCap + root.gapSize + trkCap;
                        if (cursor > rightGap) {
                            ctx.beginPath();
                            ctx.moveTo(Math.max(trkCap, rightGap), cy);
                            ctx.lineTo(cursor, cy);
                            ctx.stroke();
                        }
                        cursor = rawTail <= actCap ? -1 : x0 - actCap - root.gapSize - trkCap;
                    }
                    if (cursor >= trkCap) {
                        ctx.beginPath();
                        ctx.moveTo(trkCap, cy);
                        ctx.lineTo(Math.max(trkCap + 0.01, cursor), cy);
                        ctx.stroke();
                    }
                }

                ctx.strokeStyle = root.indicatorColor;
                ctx.lineWidth = actStroke;
                for (let i = 0; i < bars.length; ++i) {
                    strokeLinearWave(ctx, bars[i][0], bars[i][1], cy, ampPx, wl, phaseShift);
                }
            } else {
                const endP = root._displayedProgress;
                const hasActive = endP > 0;
                const x0 = actCap;
                const x1 = hasActive ? Math.max(actCap, Math.min(w - actCap, endP * w)) : 0;

                // Track: full width at 0%; separated by exact gapSize once progress > 0.
                if (root.trackVisible && trkStroke > 0) {
                    const trkStart = hasActive ? x1 + actCap + root.gapSize + trkCap : trkCap;
                    const trkEnd = w - trkCap;
                    if (endP < 1 && trkEnd >= trkStart) {
                        ctx.strokeStyle = root.trackColor;
                        ctx.lineWidth = trkStroke;
                        ctx.beginPath();
                        ctx.moveTo(trkStart, cy);
                        ctx.lineTo(Math.max(trkStart + 0.01, trkEnd), cy);
                        ctx.stroke();
                    }
                }

                // Active indicator: hidden at exact 0%, appears as a dot as soon as progress > 0.
                if (hasActive) {
                    ctx.strokeStyle = root.indicatorColor;
                    ctx.lineWidth = actStroke;
                    strokeLinearWave(ctx, x0, x1, cy, ampPx, wl, phaseShift);
                }

                // Determinate end stop indicator (4dp circle, shrinks smoothly as active bar approaches end).
                if (root.stopIndicatorVisible && root.stopIndicatorSize > 0 && endP < 1) {
                    const baseH = trkStroke > 0 ? trkStroke : actStroke;
                    let stopSize = Math.min(baseH, root.stopIndicatorSize * root._handoffFraction);
                    const stopOffset = stopSize === trkStroke ? 0 : Math.min(6, Math.max(0, (trkStroke - stopSize) * 0.5));
                    let stopX = w - stopSize - stopOffset;
                    const activeRight = hasActive ? x1 + actCap : 0;
                    if (stopX <= activeRight) {
                        stopSize = Math.max(0, stopSize - (activeRight - stopX));
                        stopX = activeRight;
                    }
                    if (stopSize > 0.1) {
                        ctx.fillStyle = root.stopIndicatorColor;
                        ctx.beginPath();
                        ctx.arc(stopX + stopSize * 0.5, cy, stopSize * 0.5, 0, Math.PI * 2);
                        ctx.fill();
                    }
                }
            }

            ctx.restore();
        }

        function paintCircular(ctx) {
            const side = Math.min(width, height);
            if (side <= 0) return;
            const cx = width * 0.5;
            const cy = height * 0.5;
            const nominalSize = root._circularNominalSize;
            const sizeScale = nominalSize > 0 ? side / nominalSize : 1;
            const actStroke = Math.min(side * 0.45, root.activeThickness * sizeScale);
            const trkStroke = Math.min(side * 0.45, root.trackThickness * sizeScale);
            const actCap = actStroke * 0.5;
            const trkCap = trkStroke * 0.5;
            const maxS = Math.max(actStroke, root.trackVisible ? trkStroke : 0);
            const scaledGap = root.gapSize * sizeScale;
            const scaledWavelength = Math.max(4, root.wavelength * sizeScale);
            const maxAmp = Math.max(0, side * 0.5 - maxS * 0.5 - 1);
            const ampCap = root.wavy ? Math.min(maxAmp, root.waveAmplitude * sizeScale) : 0;
            const ampPx = ampCap * root._ampCurrent;
            const rMid = side * 0.5 - maxS * 0.5 - ampCap;
            if (rMid <= 1) return;

            let sweepFrac = 0;
            let baseRotDeg = 0;
            if (!root.determinate) {
                const st = root.math.circularIndeterminateState(root._cycleMs);
                sweepFrac = st.sweep;
                baseRotDeg = st.rotation;
            } else if (root._handoffStage === 2) {
                sweepFrac = root._handoffStartSweep + (root.clampedProgress - root._handoffStartSweep) * root._handoffFraction;
                baseRotDeg = (root._handoffStartRotation + (360 - root._handoffStartRotation) * root._handoffFraction) % 360;
            } else {
                sweepFrac = root.clampedProgress;
                baseRotDeg = 0;
            }

            const hasActive = !root.determinate || root._handoffStage === 2 || sweepFrac > 0;
            const startRad = (-90 + baseRotDeg) * Math.PI / 180;
            const sweepRad = sweepFrac * Math.PI * 2;
            const sepRad = (actCap + scaledGap + trkCap) / rMid;

            ctx.save();
            ctx.lineCap = "round";
            ctx.lineJoin = "round";

            // Circular track: full closed circle at 0%; separated on both sides by gapSize when 0 < sweepFrac < 1.
            if (root.trackVisible && trkStroke > 0) {
                if (!hasActive) {
                    ctx.strokeStyle = root.trackColor;
                    ctx.lineWidth = trkStroke;
                    ctx.beginPath();
                    ctx.arc(cx, cy, rMid, 0, Math.PI * 2);
                    ctx.stroke();
                } else if (sweepFrac < 0.999) {
                    const tStart = startRad + sweepRad + sepRad;
                    const tEnd = startRad + Math.PI * 2 - sepRad;
                    if (tEnd > tStart) {
                        ctx.strokeStyle = root.trackColor;
                        ctx.lineWidth = trkStroke;
                        ctx.beginPath();
                        ctx.arc(cx, cy, rMid, tStart, tEnd);
                        ctx.stroke();
                    }
                }
            }

            // Circular active indicator: hidden at 0%, appears as a dot at 12 o'clock as soon as progress > 0.
            if (hasActive) {
                ctx.strokeStyle = root.indicatorColor;
                ctx.lineWidth = actStroke;
                if (sweepRad <= 0.002) {
                    const r0 = rMid + ampPx * Math.cos(root._wavePhase * Math.PI * 2);
                    const dx = cx + r0 * Math.cos(startRad);
                    const dy = cy + r0 * Math.sin(startRad);
                    ctx.fillStyle = root.indicatorColor;
                    ctx.beginPath();
                    ctx.arc(dx, dy, actCap, 0, Math.PI * 2);
                    ctx.fill();
                } else if (ampPx <= 0.05) {
                    ctx.beginPath();
                    ctx.arc(cx, cy, rMid, startRad, startRad + sweepRad);
                    ctx.stroke();
                } else {
                    const circum = 2 * Math.PI * rMid;
                    const nWaves = Math.max(5, Math.round(circum / scaledWavelength));
                    const phaseRad = root._wavePhase * Math.PI * 2;
                    const steps = Math.max(36, Math.ceil(sweepRad * rMid * 1.2));
                    const fullCircle = sweepFrac >= 0.999;
                    ctx.beginPath();
                    const count = fullCircle ? steps - 1 : steps;
                    for (let i = 0; i <= count; ++i) {
                        const u = i / steps;
                        const theta = startRad + u * sweepRad;
                        const rel = theta - startRad;
                        const r = rMid + ampPx * Math.cos(nWaves * rel + phaseRad);
                        const px = cx + r * Math.cos(theta);
                        const py = cy + r * Math.sin(theta);
                        if (i === 0) ctx.moveTo(px, py);
                        else ctx.lineTo(px, py);
                    }
                    if (fullCircle) ctx.closePath();
                    ctx.stroke();
                }
            }

            ctx.restore();
        }

        onPaint: {
            const ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            if (!root.active) return;
            if (root.isCircular) paintCircular(ctx);
            else paintLinear(ctx);
        }
    }
}
