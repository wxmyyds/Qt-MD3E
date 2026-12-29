import QtQuick
import QtQuick.Templates as T
import MD3E.Theme

Rectangle {
    id: surface

    required property T.AbstractButton control
    property bool valid: true
    required property QtObject tokens
    property color focusIndicatorColor: Theme.colors.secondary
    required property color stateLayerColor
    required property color rippleColor
    required property var targetShape
    property QtObject shapeMotion: Appearance.animation.expressiveEffects
    property bool animateSurface: true
    property real activeOverlayOpacity: 0
    property color activeOverlayColor: stateLayerColor

    readonly property bool mirrored: control.mirrored || LayoutMirroring.enabled
    readonly property QtObject toolbar: {
        for (let p = control.parent; p; p = p.parent)
            if ("_toolbarPalette" in p) return p._toolbarPalette;
        return null;
    }
    readonly property real focusOutset: control.visualFocus ? tokens.focusOffset + tokens.focusThickness : 0
    property bool _ready: false
    Component.onCompleted: _ready = true

    // A resize along the longer edge does not change any corner's limit.
    readonly property real _cornerLimit: Math.min(width, height) / 2

    function _resolveCorner(spec, key, fallbackKey) {
        const limit = _cornerLimit;
        if (typeof spec === "number")
            return Math.max(0, Math.min(spec >= 9000 ? limit : spec, limit));
        if (spec && typeof spec === "object") {
            let v = spec[key];
            if (v === undefined && fallbackKey) v = spec[fallbackKey];
            if (v === undefined) v = spec.radius ?? 0;
            return Math.max(0, Math.min(v >= 9000 ? limit : v, limit));
        }
        return 0;
    }

    property real _tl: _resolveCorner(targetShape, mirrored ? "topEnd" : "topStart", "topLeft")
    property real _tr: _resolveCorner(targetShape, mirrored ? "topStart" : "topEnd", "topRight")
    property real _br: _resolveCorner(targetShape, mirrored ? "bottomStart" : "bottomEnd", "bottomRight")
    property real _bl: _resolveCorner(targetShape, mirrored ? "bottomEnd" : "bottomStart", "bottomLeft")

    component CornerMotion: NumberAnimation {
        duration: surface.shapeMotion.duration
        easing.type: surface.shapeMotion.type
        easing.bezierCurve: surface.shapeMotion.bezierCurve
    }
    Behavior on _tl { enabled: surface._ready && surface.animateSurface; CornerMotion {} }
    Behavior on _tr { enabled: surface._ready && surface.animateSurface; CornerMotion {} }
    Behavior on _br { enabled: surface._ready && surface.animateSurface; CornerMotion {} }
    Behavior on _bl { enabled: surface._ready && surface.animateSurface; CornerMotion {} }

    // Qt 6.8's software renderer checks only radius for opaque occlusion.
    // Keep the four explicit corner radii authoritative, even when asymmetric.
    radius: Math.max(topLeftRadius, topRightRadius, bottomLeftRadius, bottomRightRadius)
    topLeftRadius: Math.max(0, Math.min(_tl, _cornerLimit))
    topRightRadius: Math.max(0, Math.min(_tr, _cornerLimit))
    bottomRightRadius: Math.max(0, Math.min(_br, _cornerLimit))
    bottomLeftRadius: Math.max(0, Math.min(_bl, _cornerLimit))

    Behavior on color {
        enabled: surface._ready && surface.animateSurface
        ColorAnimation {
            duration: Appearance.animation.expressiveEffects.duration
            easing.type: Appearance.animation.expressiveEffects.type
            easing.bezierCurve: Appearance.animation.expressiveEffects.bezierCurve
        }
    }

    Connections {
        target: surface.control
        function onVisibleChanged() {
            if (!surface.control.visible) {
                ripple.clear();
                const p = surface.control.parent;
                if (p instanceof FocusScope) {
                    if (p.focus) p.focus = false;
                } else if (surface.control.focus) {
                    surface.control.focus = false;
                }
            }
        }
        function onActiveFocusChanged() {
            if (surface.control.activeFocus && !surface.control.visible) {
                const p = surface.control.parent;
                if (p instanceof FocusScope) p.focus = false;
                else surface.control.focus = false;
            }
        }
        function onEnabledChanged() {
            if (!surface.control.enabled) ripple.clear();
        }
        function onDownChanged() {
            if (!surface.control.down) {
                ripple.finish();
                return;
            }
            const x = Math.max(0, Math.min(surface.control.pressX - surface.x, surface.width));
            const y = Math.max(0, Math.min(surface.control.pressY - surface.y, surface.height));
            ripple.startAt(x, y);
        }
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
            surface.control.focusReason = Qt.TabFocusReason;
        if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter)
            return;
        event.accepted = true;
        if (!event.isAutoRepeat && surface.control.enabled && surface.control.visible && surface.valid)
            surface.control.click();
    }
    Keys.onReleased: event => {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
            event.accepted = true;
    }

    Rectangle {
        objectName: surface.objectName + "ActiveOverlay"
        anchors.fill: parent
        visible: surface.activeOverlayOpacity > 0
        opacity: surface.activeOverlayOpacity
        color: surface.activeOverlayColor
        topLeftRadius: surface.topLeftRadius
        topRightRadius: surface.topRightRadius
        bottomRightRadius: surface.bottomRightRadius
        bottomLeftRadius: surface.bottomLeftRadius
        Accessible.ignored: true
    }

    Rectangle {
        objectName: surface.objectName + "Focus"
        visible: surface.control.enabled && surface.control.visualFocus
        anchors.fill: parent
        anchors.margins: -surface.focusOutset
        color: "transparent"
        topLeftRadius: surface.topLeftRadius - anchors.margins
        topRightRadius: surface.topRightRadius - anchors.margins
        bottomRightRadius: surface.bottomRightRadius - anchors.margins
        bottomLeftRadius: surface.bottomLeftRadius - anchors.margins
        border.width: surface.tokens.focusThickness
        border.color: surface.focusIndicatorColor
        antialiasing: true
        Accessible.ignored: true
    }

    StateLayer {
        objectName: surface.objectName + "State"
        anchors.fill: parent
        topLeftRadius: surface.topLeftRadius
        topRightRadius: surface.topRightRadius
        bottomRightRadius: surface.bottomRightRadius
        bottomLeftRadius: surface.bottomLeftRadius
        enabled: surface.control.enabled
        hovered: surface.control.hovered
        focused: surface.control.visualFocus
        color: surface.stateLayerColor
    }

    RippleEffect {
        id: ripple
        objectName: surface.objectName + "Ripple"
        anchors.fill: parent
        enabled: surface.control.enabled && surface.valid && surface.control.visible
        color: surface.rippleColor
        topLeftRadius: surface.topLeftRadius
        topRightRadius: surface.topRightRadius
        bottomRightRadius: surface.bottomRightRadius
        bottomLeftRadius: surface.bottomLeftRadius
    }
}
