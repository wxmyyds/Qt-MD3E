import QtQuick
import MD3E.Theme

Item {
    id: root

    Accessible.ignored: true

    property color color: Theme.colors.onSurface
    property real effectOpacity: Appearance.interaction.rippleOpacity
    property int fadeInDuration: Appearance.interaction.rippleFadeInDuration
    property int expandDuration: Appearance.interaction.rippleExpandDuration
    property int fadeOutDuration: Appearance.interaction.rippleFadeOutDuration
    property real startRadiusFactor: Appearance.interaction.rippleStartRadiusFactor
    property bool bounded: true
    property real radius: Math.hypot(width, height) / 2 + (bounded ? Appearance.interaction.rippleRadiusPadding : 0)
    property real shapeRadius: 0
    property real leftRadius: shapeRadius
    property real rightRadius: shapeRadius
    property real topLeftRadius: leftRadius
    property real bottomLeftRadius: leftRadius
    property real topRightRadius: rightRadius
    property real bottomRightRadius: rightRadius

    readonly property bool active: canvas.started
    readonly property real progress: canvas.travel
    readonly property real alpha: canvas.strength
    readonly property real centerX: active && bounded ? canvas.origin.x + (width / 2 - canvas.origin.x) * progress : width / 2
    readonly property real centerY: active && bounded ? canvas.origin.y + (height / 2 - canvas.origin.y) * progress : height / 2
    readonly property real targetDiameter: active && Number.isFinite(radius) ? 2 * Math.max(0, radius) : 0
    readonly property real currentRadius: active ? (1 - canvas.growth) * Math.min(targetDiameter / 2, Math.max(width, height) * startRadiusFactor)
        + canvas.growth * targetDiameter / 2 : 0

    function startAt(x, y) {
        if (!enabled)
            return;
        canvas.resetMotion();
        canvas.origin = Qt.point(x, y);
        canvas.started = true;
        fadeIn.start();
        expansion.start();
    }

    function finish() {
        if (!active || canvas.released)
            return;
        canvas.released = true;
        if (!expansion.running)
            canvas.beginFadeOut();
    }

    function clear() {
        canvas.started = false;
        canvas.resetMotion();
    }

    onEnabledChanged: if (!enabled) clear()
    onColorChanged: if (active) canvas.requestPaint()
    onTopLeftRadiusChanged: if (active) canvas.requestPaint()
    onBottomLeftRadiusChanged: if (active) canvas.requestPaint()
    onTopRightRadiusChanged: if (active) canvas.requestPaint()
    onBottomRightRadiusChanged: if (active) canvas.requestPaint()
    onCurrentRadiusChanged: if (active) canvas.requestPaint()
    onBoundedChanged: if (active) canvas.requestPaint()
    onCenterXChanged: if (active) canvas.requestPaint()
    onCenterYChanged: if (active) canvas.requestPaint()

    ParallelAnimation {
        id: expansion
        NumberAnimation {
            target: canvas
            property: "travel"
            to: 1
            duration: Math.max(0, root.expandDuration)
        }
        NumberAnimation {
            target: canvas
            property: "growth"
            to: 1
            duration: Math.max(0, root.expandDuration)
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Appearance.curves.fastOutSlowIn
        }
        onFinished: if (canvas.released) canvas.beginFadeOut()
    }

    NumberAnimation {
        id: fadeIn
        target: canvas
        property: "strength"
        to: 1
        duration: Math.max(0, root.fadeInDuration)
    }

    NumberAnimation {
        id: fadeOut
        target: canvas
        property: "strength"
        to: 0
        duration: Math.max(0, root.fadeOutDuration)
        onFinished: root.clear()
    }

    Canvas {
        id: canvas
        anchors.centerIn: parent
        width: root.bounded ? root.width : Math.ceil(root.targetDiameter)
        height: root.bounded ? root.height : width
        visible: root.active
        opacity: root.effectOpacity * root.alpha
        antialiasing: true
        renderStrategy: Canvas.Cooperative

        property bool started: false
        property bool released: false
        property point origin
        property real travel: 0
        property real growth: 0
        property real strength: 0

        function resetMotion() {
            expansion.stop();
            fadeIn.stop();
            fadeOut.stop();
            released = false;
            travel = 0;
            growth = 0;
            strength = 0;
        }

        function beginFadeOut() {
            fadeIn.stop();
            fadeOut.start();
        }

        onVisibleChanged: if (visible) requestPaint()
        onWidthChanged: if (visible) requestPaint()
        onHeightChanged: if (visible) requestPaint()
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            ctx.clearRect(0, 0, width, height);
            if (!root.active || width <= 0 || height <= 0)
                return;

            if (root.bounded) {
                const limit = Math.min(width, height) / 2;
                const tl = Math.max(0, Math.min(root.topLeftRadius, limit));
                const tr = Math.max(0, Math.min(root.topRightRadius, limit));
                const br = Math.max(0, Math.min(root.bottomRightRadius, limit));
                const bl = Math.max(0, Math.min(root.bottomLeftRadius, limit));
                ctx.beginPath();
                ctx.moveTo(tl, 0);
                ctx.arcTo(width, 0, width, height, tr);
                ctx.arcTo(width, height, 0, height, br);
                ctx.arcTo(0, height, 0, 0, bl);
                ctx.arcTo(0, 0, width, 0, tl);
                ctx.closePath();
                ctx.clip();
            }

            ctx.fillStyle = root.color;
            ctx.beginPath();
            ctx.arc(root.centerX - x, root.centerY - y, Math.max(0, root.currentRadius), 0, Math.PI * 2);
            ctx.fill();
        }
    }
}
