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
    readonly property LoadingShapes shapes: LoadingIndicatorDefaults._shapes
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

                const pts = morphs.interpolate(idx, t, scale);
                let minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity;
                for (let j = 0; j < pts.length; j += 2) {
                    const x = pts[j], y = pts[j + 1];
                    if (x < minX) minX = x;
                    if (x > maxX) maxX = x;
                    if (y < minY) minY = y;
                    if (y > maxY) maxY = y;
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
