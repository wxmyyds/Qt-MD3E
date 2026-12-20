import QtQuick
import MD3E.Theme

// Shared by raised surfaces. Follow the painted corners, including connected buttons.
Canvas {
    id: shadow
    required property real targetElevation
    required property color tint
    required property real leftCorner
    property real rightCorner: leftCorner
    property real elevation: targetElevation
    property real blur: elevation <= 1 ? 3 : Math.max(6, elevation)
    property real offsetY: elevation <= 1 ? 1 : Math.max(2, elevation / 2)
    readonly property real bleed: Math.ceil(blur + offsetY)
    anchors.fill: parent
    anchors.margins: -bleed
    z: -1
    visible: targetElevation > 0
    Accessible.ignored: true

    Behavior on elevation {
        enabled: shadow.targetElevation > 0
        NumberAnimation {
            duration: Appearance.animation.expressiveFastEffects.duration
            easing.type: Appearance.animation.expressiveFastEffects.type
            easing.bezierCurve: Appearance.animation.expressiveFastEffects.bezierCurve
        }
    }
    onVisibleChanged: if (visible) requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onLeftCornerChanged: requestPaint()
    onRightCornerChanged: requestPaint()
    onTintChanged: requestPaint()
    onElevationChanged: requestPaint()
    onBlurChanged: requestPaint()
    onOffsetYChanged: requestPaint()
    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        ctx.clearRect(0, 0, width, height);
        const w = width - bleed, h = height - bleed;
        if (w <= bleed || h <= bleed || elevation <= 0)
            return;
        ctx.beginPath();
        ctx.moveTo(bleed + leftCorner, bleed);
        ctx.arcTo(w, bleed, w, h, rightCorner);
        ctx.arcTo(w, h, bleed, h, rightCorner);
        ctx.arcTo(bleed, h, bleed, bleed, leftCorner);
        ctx.arcTo(bleed, bleed, w, bleed, leftCorner);
        ctx.closePath();
        ctx.shadowColor = tint;
        ctx.shadowOffsetY = offsetY;
        ctx.shadowBlur = blur;
        ctx.globalAlpha = 0.15 * Math.min(1, elevation);
        ctx.fill();
        ctx.shadowBlur = blur / 2;
        ctx.globalAlpha = 0.30 * Math.min(1, elevation);
        ctx.fill();
    }
}
