import QtQuick
import MD3E.Theme

// Material 3 bounded ripple clipped to its parent surface. Press starts the
// ripple at the pointer; release schedules the fade-out after the expansion
// phase completes. clear() resets everything immediately.
Item {
    id: root

    property color color: Appearance.colors.colOnSurface
    property real effectOpacity: Appearance.interaction.rippleOpacity
    property int fadeInDuration: Appearance.interaction.rippleFadeInDuration
    property int expandDuration: Appearance.interaction.rippleExpandDuration
    property int fadeOutDuration: Appearance.interaction.rippleFadeOutDuration
    property real startRadiusFactor: Appearance.interaction.rippleStartRadiusFactor
    property real shapeRadius: 0
    property real targetDiameter: 0

    property bool _active: false
    property real _pressX: 0
    property real _pressY: 0
    property real _startRadius: 0
    property real _endRadius: 0
    property real _startTime: 0
    property real _finishAt: -1
    property real _elapsed: 0

    readonly property bool active: root._active
    readonly property real centerX: root._centerX
    readonly property real centerY: root._centerY
    readonly property real progress: root._progress
    readonly property real radius: root._radius
    readonly property real alpha: root._alpha

    property real _centerX: 0
    property real _centerY: 0
    property real _progress: 0
    property real _radius: 0
    property real _alpha: 0

    function easeFastOutSlowIn(fraction) {
        if (fraction <= 0)
            return 0;
        if (fraction >= 1)
            return 1;
        let low = 0;
        let high = 1;
        let t = fraction;
        for (let i = 0; i < 16; i++) {
            t = (low + high) / 2;
            const x = 3 * (1 - t) * (1 - t) * t * 0.4
                + 3 * (1 - t) * t * t * 0.2 + t * t * t;
            if (x < fraction)
                low = t;
            else
                high = t;
        }
        return 3 * (1 - t) * t * t + t * t * t;
    }

    function startAt(x, y) {
        if (!root.enabled)
            return;
        root.clear();
        root._pressX = x;
        root._pressY = y;
        root._startRadius = Math.max(root.width, root.height) * root.startRadiusFactor;
        root._endRadius = Math.hypot(root.width, root.height) / 2 + 10;
        root.targetDiameter = root._endRadius * 2;
        root._startTime = Date.now();
        root._finishAt = -1;
        root._elapsed = 0;
        root._progress = 0;
        root._radius = root._startRadius;
        root._centerX = x;
        root._centerY = y;
        root._alpha = 0;
        root._active = true;
        frameTimer.start();
        canvas.requestPaint();
    }

    function finish() {
        if (!root._active || root._finishAt >= 0)
            return;
        root._finishAt = Math.max(0, Date.now() - root._startTime);
        root.updateFrame();
    }

    function clear() {
        frameTimer.stop();
        root._active = false;
        root._elapsed = 0;
        root._finishAt = -1;
        root._progress = 0;
        root._radius = 0;
        root._alpha = 0;
        root._centerX = root.width / 2;
        root._centerY = root.height / 2;
        root.targetDiameter = 0;
        canvas.requestPaint();
    }

    function updateFrame() {
        if (!root._active)
            return;
        const now = Math.max(0, Date.now() - root._startTime);
        root._elapsed = now;
        const expandFraction = root.expandDuration > 0
            ? Math.min(now / root.expandDuration, 1) : 1;
        root._progress = expandFraction;
        const eased = root.easeFastOutSlowIn(expandFraction);
        root._radius = root._startRadius + (root._endRadius - root._startRadius) * eased;
        root._centerX = root._pressX + (root.width / 2 - root._pressX) * expandFraction;
        root._centerY = root._pressY + (root.height / 2 - root._pressY) * expandFraction;

        const fadeStart = root._finishAt < 0
            ? Infinity : Math.max(root.expandDuration, root._finishAt);
        const fadingOut = root._finishAt >= 0 && now >= fadeStart;
        if (fadingOut) {
            root._alpha = root.fadeOutDuration > 0
                ? Math.max(0, 1 - (now - fadeStart) / root.fadeOutDuration) : 0;
        } else {
            root._alpha = root.fadeInDuration > 0
                ? Math.min(now / root.fadeInDuration, 1) : 1;
        }

        if (root._finishAt >= 0 && now >= fadeStart + root.fadeOutDuration) {
            root.clear();
            return;
        }
        canvas.requestPaint();
    }

    clip: true

    onColorChanged: canvas.requestPaint()
    onEffectOpacityChanged: canvas.requestPaint()
    onShapeRadiusChanged: canvas.requestPaint()
    onEnabledChanged: {
        if (!root.enabled)
            root.clear();
    }

    Timer {
        id: frameTimer

        interval: 16
        repeat: true
        onTriggered: root.updateFrame()
    }

    Canvas {
        id: canvas

        anchors.fill: parent
        visible: root.active
        antialiasing: true
        renderStrategy: Canvas.Cooperative

        onVisibleChanged: {
            if (visible)
                requestPaint();
        }
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            ctx.clearRect(0, 0, width, height);
            if (!root.active || width <= 0 || height <= 0)
                return;

            const radius = Math.min(root.shapeRadius, width / 2, height / 2);
            ctx.beginPath();
            ctx.moveTo(radius, 0);
            ctx.arcTo(width, 0, width, height, radius);
            ctx.arcTo(width, height, 0, height, radius);
            ctx.arcTo(0, height, 0, 0, radius);
            ctx.arcTo(0, 0, width, 0, radius);
            ctx.closePath();
            ctx.clip();

            ctx.globalAlpha = root.effectOpacity * root.alpha;
            ctx.fillStyle = String(root.color);
            ctx.beginPath();
            ctx.arc(root.centerX, root.centerY, root.radius, 0, Math.PI * 2);
            ctx.fill();
        }
    }
}
