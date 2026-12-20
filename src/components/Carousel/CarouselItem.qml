import QtQuick
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme

T.Button {
    id: control
    required property Item view
    required property CarouselLayout metrics
    required property int itemIndex
    required property var entry
    readonly property var slot: metrics.placement(itemIndex)
    readonly property bool onScreen: slot.size > 0 && slot.start < metrics.extent && slot.start + slot.size > 0
    readonly property bool lifted: enabled && hovered && !down && !visualFocus
    readonly property real corner: metrics.vertical ? 0 : Math.max(0, Math.min(width / 2, height / 2, shapeRadius))
    property real shapeRadius: down ? Appearance.carousel.pressedRadius : Appearance.carousel.radius
    Behavior on shapeRadius {
        enabled: !control.view.reducedMotion
        NumberAnimation {
            duration: Appearance.animation.expressiveFastSpatial.duration
            easing.type: Appearance.animation.expressiveFastSpatial.type
            easing.bezierCurve: Appearance.animation.expressiveFastSpatial.bezierCurve
        }
    }
    objectName: "carouselItem-" + itemIndex
    x: metrics.vertical ? 0 : view.rtl ? view.width - slot.start - width : slot.start
    y: metrics.vertical ? slot.start : view.verticalPadding
    width: metrics.vertical ? view.width : slot.size
    height: metrics.itemHeight
    z: visualFocus ? 2 : lifted ? 1 : 0
    enabled: entry?.enabled !== false
    padding: 0
    focusPolicy: Qt.StrongFocus
    hoverEnabled: true
    Accessible.role: Accessible.Button
    Accessible.name: entry.text
    Accessible.description: qsTr("%1 / %2").arg(itemIndex + 1).arg(view.count)
    onVisibleChanged: if (!visible && focus) focus = false
    onOnScreenChanged: if (!onScreen && focus) focus = false
    onDownChanged: {
        if (down)
            ripple.startAt(pressX, pressY);
        else
            ripple.finish();
    }
    Keys.onPressed: event => {
        const key = event.key;
        if (key === Qt.Key_Return || key === Qt.Key_Enter) {
            event.accepted = true;
            if (!event.isAutoRepeat)
                click();
        } else if (!metrics.vertical && (key === Qt.Key_Down || key === Qt.Key_Up)) {
            event.accepted = true;
            view.leave(key === Qt.Key_Down);
        } else if (metrics.vertical ? key === Qt.Key_Down || key === Qt.Key_Up : key === Qt.Key_Right || key === Qt.Key_Left) {
            event.accepted = true;
            const delta = (metrics.vertical ? key === Qt.Key_Down : (key === Qt.Key_Right) !== view.rtl) ? 1 : -1;
            view.focusItem(itemIndex + delta, delta);
        }
    }
    background: Rectangle {
        visible: control.onScreen
        color: control.view.containerColor
        radius: control.corner
        SurfaceShadow {
            objectName: "carouselShadow"
            targetElevation: control.lifted ? Appearance.carousel.hoveredElevation : 0
            tint: control.view.shadowColor
            leftCorner: control.corner
        }
    }
    contentItem: Item {
        visible: control.onScreen
        Item {
            anchors.fill: parent
            clip: true
            Loader {
                id: media
                objectName: "carouselMedia"
                readonly property int index: control.itemIndex
                readonly property var modelData: control.entry
                readonly property real visibleWidth: parent.width
                readonly property real visibleHeight: parent.height
                readonly property string sizeClass: !control.metrics.dynamic ? "large"
                    : visibleWidth <= control.metrics.small ? "small" : visibleWidth + 0.5 < control.metrics.large ? "medium" : "large"
                readonly property real bleed: control.view.reducedMotion ? 0
                    : Math.min(control.metrics.extent / 2, control.slot.size) * Appearance.carousel.parallax
                readonly property real parallaxOffset: Math.max(-bleed, Math.min(bleed,
                    (control.metrics.extent - control.slot.size - 2 * control.slot.start) * Appearance.carousel.parallax / 2))
                active: control.onScreen && control.visible
                enabled: false
                width: visibleWidth + (control.metrics.vertical ? 0 : 2 * bleed)
                height: visibleHeight + (control.metrics.vertical ? 2 * bleed : 0)
                x: control.metrics.vertical ? 0 : -bleed + (control.view.rtl ? -parallaxOffset : parallaxOffset)
                y: control.metrics.vertical ? -bleed + parallaxOffset : 0
                opacity: control.enabled ? 1 : Appearance.carousel.disabledOpacity
                sourceComponent: control.view.delegate
            }
            // Paint only the four corner cutouts, in the carousel's solid backdrop color.
            Repeater {
                model: 4
                Canvas {
                    required property int index
                    readonly property color tint: control.view.color
                    width: Math.ceil(control.corner)
                    height: width
                    x: index % 2 ? parent.width - width : 0
                    y: index >= 2 ? parent.height - height : 0
                    rotation: [0, 90, 270, 180][index]
                    visible: width > 0
                    onTintChanged: requestPaint()
                    onWidthChanged: requestPaint()
                    onPaint: {
                        const ctx = getContext("2d");
                        ctx.reset();
                        ctx.clearRect(0, 0, width, height);
                        ctx.fillStyle = tint;
                        ctx.beginPath();
                        ctx.moveTo(0, 0);
                        ctx.lineTo(width, 0);
                        ctx.arcTo(0, 0, 0, height, width);
                        ctx.closePath();
                        ctx.fill();
                    }
                }
            }
        }
        StateLayer {
            objectName: "carouselState"
            anchors.fill: parent
            visible: !ripple.active && control.enabled
            color: control.view.stateLayerColor
            layerRadius: control.corner
            hovered: control.hovered
            focused: control.visualFocus
        }
        RippleEffect {
            id: ripple
            objectName: "carouselRipple"
            anchors.fill: parent
            shapeRadius: control.corner
            color: control.view.rippleColor
            enabled: control.enabled && control.visible && control.onScreen
        }
        Rectangle {
            anchors.fill: parent
            visible: control.view.outlined
            radius: control.corner
            color: "transparent"
            border.width: Appearance.carousel.outlineWidth
            border.color: !control.enabled ? ColorScheme.applyAlpha(control.view.outlineColor, Appearance.carousel.disabledOutlineOpacity)
                : control.visualFocus ? Theme.colors.onSurface : control.view.outlineColor
        }
        Rectangle {
            objectName: "carouselFocus"
            visible: control.enabled && control.visualFocus
            anchors.fill: parent
            readonly property real outset: Appearance.carousel.focusOffset + border.width
            anchors.margins: control.metrics.vertical || !control.metrics.dynamic ? outset : -outset
            radius: Math.max(0, control.corner - anchors.margins)
            color: "transparent"
            border.width: Appearance.carousel.focusThickness
            border.color: control.view.focusIndicatorColor
            Accessible.ignored: true
        }
    }
}
