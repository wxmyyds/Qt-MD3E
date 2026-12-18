import QtQuick
import MD3E.Theme

// Radial press feedback clipped to its parent surface. Call startAt(x, y) on
// press, finish() on release to shorten the remaining expansion, and clear()
// to reset immediately.
Item {
    id: root

    property color color: Appearance.colors.colOnSurface
    property real effectOpacity: Appearance.interaction.rippleOpacity
    property int duration: Appearance.interaction.rippleDuration
    property int easingType: Appearance.interaction.rippleEasing
    property real shapeRadius: 0
    property real targetDiameter: 0

    readonly property bool active: progressAnimation.running || ripple.progress > 0
    readonly property real centerX: ripple.centerX
    readonly property real centerY: ripple.centerY
    readonly property real progress: ripple.progress

    function startAt(x, y) {
        if (!root.enabled)
            return;
        root.clear();
        ripple.centerX = x;
        ripple.centerY = y;
        root.targetDiameter = Math.hypot(root.width, root.height) * 2.2;
        progressAnimation.from = 0;
        progressAnimation.to = 1;
        progressAnimation.duration = root.duration;
        progressAnimation.restart();
    }

    function finish() {
        if (!progressAnimation.running)
            return;
        progressAnimation.stop();
        progressAnimation.from = ripple.progress;
        progressAnimation.to = 1;
        progressAnimation.duration = Math.max(80, root.duration * (1 - ripple.progress) * 0.3);
        progressAnimation.restart();
    }

    function clear() {
        progressAnimation.stop();
        ripple.progress = 0;
        root.targetDiameter = 0;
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

    QtObject {
        id: ripple

        property real centerX: root.width / 2
        property real centerY: root.height / 2
        property real progress: 0

        onProgressChanged: canvas.requestPaint()
        onCenterXChanged: canvas.requestPaint()
        onCenterYChanged: canvas.requestPaint()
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

            ctx.globalAlpha = root.effectOpacity * (1 - ripple.progress);
            ctx.fillStyle = String(root.color);
            ctx.beginPath();
            ctx.arc(ripple.centerX, ripple.centerY, root.targetDiameter * ripple.progress / 2, 0, Math.PI * 2);
            ctx.fill();
        }
    }

    NumberAnimation {
        id: progressAnimation

        target: ripple
        property: "progress"
        easing.type: root.easingType
        onFinished: root.clear()
    }
}
