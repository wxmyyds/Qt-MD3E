import QtQuick
import MD3E.Theme

Item {
    id: root

    property real progress: NaN
    property color indicatorColor: _contained
        ? LoadingIndicatorDefaults.containedIndicatorColor
        : LoadingIndicatorDefaults.indicatorColor
    property color containerColor: LoadingIndicatorDefaults.containedContainerColor
    property real containerShape: LoadingIndicatorDefaults.containerShape
    property var polygons: null

    property bool _contained: false

    readonly property QtObject spec: Appearance.loadingIndicator
    readonly property LoadingShapes shapes: LoadingShapes {}
    readonly property bool determinate: Number.isFinite(progress)
    readonly property real clampedProgress: determinate ? Math.max(0, Math.min(1, progress)) : 0
    readonly property bool valid: determinate || Number.isNaN(progress)

    readonly property real value: determinate ? Math.round(clampedProgress * 100) : 0
    readonly property real minimumValue: 0
    readonly property real maximumValue: 100

    property real _elapsedMs: 0
    property int _morphIndex: 0
    property real _morphProgress: 0
    property real _quarterAngle: 90
    property real _globalAngle: 0

    implicitWidth: LoadingIndicatorDefaults.containerWidth
    implicitHeight: LoadingIndicatorDefaults.containerHeight
    visible: valid
    Accessible.role: Accessible.ProgressBar

    function resetAnimation() {
        _elapsedMs = 0;
        _morphIndex = 0;
        _morphProgress = 0;
        _quarterAngle = 90;
        _globalAngle = 0;
    }

    function advance(ms) {
        if (!(ms > 0)) return;
        _elapsedMs += ms;
        const interval = Math.max(1, spec.morphInterval);
        const step = Math.floor(_elapsedMs / interval);
        const localSec = (_elapsedMs - step * interval) / 1000;
        const n = shapes.indeterminateMorphs.length;
        _morphIndex = step % n;
        _quarterAngle = (90 + step * 90) % 360;
        _globalAngle = ((_elapsedMs % Math.max(1, spec.rotationDuration)) / Math.max(1, spec.rotationDuration)) * 360;

        const settleSec = 0.298;
        if (localSec >= settleSec) {
            _morphProgress = 1;
        } else {
            const omega = Math.sqrt(spec.morphStiffness);
            const decay = spec.morphDamping * omega;
            const freq = Math.sqrt(Math.max(0, spec.morphStiffness - decay * decay));
            const e = Math.exp(-decay * localSec);
            const s = freq > 0 ? Math.sin(freq * localSec) / freq : localSec;
            _morphProgress = 1 - e * (Math.cos(freq * localSec) + decay * s);
        }
        canvas.requestPaint();
    }

    onDeterminateChanged: { resetAnimation(); canvas.requestPaint(); }
    onClampedProgressChanged: canvas.requestPaint()
    onIndicatorColorChanged: canvas.requestPaint()
    onContainerColorChanged: canvas.requestPaint()
    on_ContainedChanged: canvas.requestPaint()
    onVisibleChanged: if (visible) canvas.requestPaint()

    FrameAnimation {
        running: root.valid && !root.determinate && root.visible && root.width > 0 && root.height > 0
        onTriggered: root.advance(frameTime * 1000)
    }

    Item {
        id: viewport
        objectName: "loadingViewport"
        readonly property real extent: Math.max(0, Math.min(root.width, root.height))
        width: extent
        height: extent
        anchors.centerIn: parent
        visible: root.valid && extent > 0

        Rectangle {
            objectName: "loadingContainer"
            anchors.fill: parent
            radius: Math.min(width / 2, root.containerShape)
            visible: root._contained
            color: root.containerColor
            antialiasing: true
        }

        Canvas {
            id: canvas
            objectName: "loadingCanvas"
            anchors.fill: parent
            antialiasing: true
            renderStrategy: Canvas.Cooperative

            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()

            onPaint: {
                const ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                const side = Math.min(width, height);
                if (!root.valid || side <= 0) return;

                const morphs = root.determinate ? shapes.determinateMorphs : shapes.indeterminateMorphs;
                const polyScale = root.determinate ? shapes.determinateScale : shapes.indeterminateScale;
                const activeRatio = Math.max(0, root.spec.indicatorSize) / Math.max(1, root.spec.containerSize);
                const scale = side * polyScale * activeRatio;
                if (scale <= 0) return;

                let idx = 0, t = 0, angleDeg = 0;
                if (root.determinate) {
                    const p = root.clampedProgress;
                    idx = Math.min(morphs.length - 1, Math.floor(morphs.length * p));
                    t = (p === 1 && idx === morphs.length - 1) ? 1 : (p * morphs.length) % 1;
                    angleDeg = -p * 180;
                } else {
                    idx = root._morphIndex;
                    t = root._morphProgress;
                    angleDeg = t * 90 + root._quarterAngle + root._globalAngle;
                }

                const data = morphs[idx];
                const n = data.length;
                if (!n) return;

                let minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity;
                const pts = new Array(n >> 1);
                for (let i = 0, j = 0; i < n; i += 16, j += 8) {
                    const u = 1 - t;
                    const a0x = (u * data[i] + t * data[i + 8]) * scale;
                    const a0y = (u * data[i + 1] + t * data[i + 9]) * scale;
                    const c0x = (u * data[i + 2] + t * data[i + 10]) * scale;
                    const c0y = (u * data[i + 3] + t * data[i + 11]) * scale;
                    const c1x = (u * data[i + 4] + t * data[i + 12]) * scale;
                    const c1y = (u * data[i + 5] + t * data[i + 13]) * scale;
                    const a1x = (u * data[i + 6] + t * data[i + 14]) * scale;
                    const a1y = (u * data[i + 7] + t * data[i + 15]) * scale;
                    pts[j] = a0x; pts[j + 1] = a0y;
                    pts[j + 2] = c0x; pts[j + 3] = c0y;
                    pts[j + 4] = c1x; pts[j + 5] = c1y;
                    pts[j + 6] = a1x; pts[j + 7] = a1y;
                    const lx = Math.min(a0x, c0x, c1x, a1x), hx = Math.max(a0x, c0x, c1x, a1x);
                    const ly = Math.min(a0y, c0y, c1y, a1y), hy = Math.max(a0y, c0y, c1y, a1y);
                    if (lx < minX) minX = lx;
                    if (hx > maxX) maxX = hx;
                    if (ly < minY) minY = ly;
                    if (hy > maxY) maxY = hy;
                }

                const cx = (minX + maxX) * 0.5;
                const cy = (minY + maxY) * 0.5;

                ctx.save();
                ctx.translate(width * 0.5, height * 0.5);
                ctx.rotate(angleDeg * Math.PI / 180);
                ctx.fillStyle = root.indicatorColor;
                ctx.beginPath();
                ctx.moveTo(pts[0] - cx, pts[1] - cy);
                for (let j = 0; j < pts.length; j += 8) {
                    ctx.bezierCurveTo(
                        pts[j + 2] - cx, pts[j + 3] - cy,
                        pts[j + 4] - cx, pts[j + 5] - cy,
                        pts[j + 6] - cx, pts[j + 7] - cy
                    );
                }
                ctx.closePath();
                ctx.fill();
                ctx.restore();
            }
        }
    }
}
