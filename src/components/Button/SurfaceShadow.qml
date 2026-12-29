import QtQuick
import MD3E.Theme

// Shared by raised surfaces. Follow the painted corners, including asymmetric shapes.
Canvas {
    id: shadow
    required property real targetElevation
    required property color tint
    property real leftCorner: 0
    property real rightCorner: leftCorner
    property real topLeftCorner: leftCorner
    property real bottomLeftCorner: leftCorner
    property real topRightCorner: rightCorner
    property real bottomRightCorner: rightCorner
    property bool snapWhenDisabled: false
    property real elevation: targetElevation
    property real blur: elevation <= 1 ? 3 : Math.max(6, elevation)
    property real offsetY: elevation <= 1 ? 1 : Math.max(2, elevation / 2)
    readonly property real bleed: Math.ceil(blur + offsetY)
    property bool _ready: false
    Component.onCompleted: _ready = true
    anchors.fill: parent
    anchors.margins: -bleed
    z: -1
    visible: elevation > 0.01
    Accessible.ignored: true

    Behavior on elevation {
        enabled: shadow._ready && shadow.enabled && !shadow.snapWhenDisabled
        NumberAnimation {
            duration: Appearance.animation.expressiveFastEffects.duration
            easing.type: Appearance.animation.expressiveFastEffects.type
            easing.bezierCurve: Appearance.animation.expressiveFastEffects.bezierCurve
        }
    }
    onVisibleChanged: if (visible) requestPaint()
    onTopLeftCornerChanged: if (visible) requestPaint()
    onBottomLeftCornerChanged: if (visible) requestPaint()
    onTopRightCornerChanged: if (visible) requestPaint()
    onBottomRightCornerChanged: if (visible) requestPaint()
    onTintChanged: if (visible) requestPaint()
    onElevationChanged: if (visible) requestPaint()
    onBlurChanged: if (visible) requestPaint()
    onOffsetYChanged: if (visible) requestPaint()
    onPaint: {
        // Canvas also schedules a first paint for hidden items.
        if (!visible) return;
        const ctx = getContext("2d");
        ctx.reset();
        ctx.clearRect(0, 0, width, height);
        const w = width - bleed, h = height - bleed;
        if (w <= bleed || h <= bleed)
            return;
        const limit = Math.min(w - bleed, h - bleed) / 2;
        const tl = Math.max(0, Math.min(topLeftCorner, limit));
        const tr = Math.max(0, Math.min(topRightCorner, limit));
        const br = Math.max(0, Math.min(bottomRightCorner, limit));
        const bl = Math.max(0, Math.min(bottomLeftCorner, limit));
        ctx.beginPath();
        ctx.moveTo(bleed + tl, bleed);
        ctx.arcTo(w, bleed, w, h, tr);
        ctx.arcTo(w, h, bleed, h, br);
        ctx.arcTo(bleed, h, bleed, bleed, bl);
        ctx.arcTo(bleed, bleed, w, bleed, tl);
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
