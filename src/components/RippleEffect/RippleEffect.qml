pragma ComponentBehavior: Bound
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

    readonly property bool active: inkLoader.item?.started ?? false
    readonly property real progress: inkLoader.item?.travel ?? 0
    readonly property real alpha: inkLoader.item?.strength ?? 0
    readonly property real centerX: active && bounded ? inkLoader.item.origin.x + (width / 2 - inkLoader.item.origin.x) * progress : width / 2
    readonly property real centerY: active && bounded ? inkLoader.item.origin.y + (height / 2 - inkLoader.item.origin.y) * progress : height / 2
    readonly property real targetDiameter: active && Number.isFinite(radius) ? 2 * Math.max(0, radius) : 0
    readonly property real currentRadius: active ? (1 - inkLoader.item.growth) * Math.min(targetDiameter / 2, Math.max(width, height) * startRadiusFactor)
        + inkLoader.item.growth * targetDiameter / 2 : 0

    function startAt(x, y) {
        if (!enabled) return;
        inkLoader.active = true;
        inkLoader.item.begin(x, y);
    }

    function finish() {
        if (active) inkLoader.item.release();
    }

    function clear() {
        if (!inkLoader.item) return;
        inkLoader.item.started = false;
        inkLoader.item.resetMotion();
        inkLoader.active = false;
    }

    onEnabledChanged: if (!enabled) clear()
    onColorChanged: if (active) inkLoader.item.requestPaint()
    onTopLeftRadiusChanged: if (active) inkLoader.item.requestPaint()
    onBottomLeftRadiusChanged: if (active) inkLoader.item.requestPaint()
    onTopRightRadiusChanged: if (active) inkLoader.item.requestPaint()
    onBottomRightRadiusChanged: if (active) inkLoader.item.requestPaint()
    onCurrentRadiusChanged: if (active) inkLoader.item.requestPaint()
    onBoundedChanged: if (active) inkLoader.item.requestPaint()
    onCenterXChanged: if (active) inkLoader.item.requestPaint()
    onCenterYChanged: if (active) inkLoader.item.requestPaint()

    // Create the paint surface and its animations together, only for a live ripple.
    Loader {
        id: inkLoader
        active: false
        anchors.centerIn: parent
        sourceComponent: Ink {}
    }

    component Ink: Canvas {
        id: canvas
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

        function begin(x, y) {
            resetMotion();
            origin = Qt.point(x, y);
            started = true;
            fadeIn.start();
            expansion.start();
        }

        function release() {
            if (released) return;
            released = true;
            if (!expansion.running) beginFadeOut();
        }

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

        onVisibleChanged: if (visible) requestPaint()
        onPaint: {
            if (!visible) return;
            const ctx = getContext("2d");
            ctx.reset();
            ctx.clearRect(0, 0, width, height);
            if (width <= 0 || height <= 0)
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
            ctx.arc(root.centerX - inkLoader.x, root.centerY - inkLoader.y, Math.max(0, root.currentRadius), 0, Math.PI * 2);
            ctx.fill();
        }
    }
}
