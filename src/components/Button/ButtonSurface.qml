import QtQuick
import QtQuick.Templates as T
import MD3E.Theme

Rectangle {
    id: surface

    required property T.AbstractButton control
    required property bool valid
    required property QtObject tokens
    required property color focusIndicatorColor
    required property color stateLayerColor
    required property color rippleColor

    Binding {
        target: surface.control
        property: "enabled"
        when: !surface.valid
        value: false
    }

    Connections {
        target: surface.control
        function onVisibleChanged() {
            if (!control.visible && control.focus)
                control.focus = false;
        }
        function onActiveFocusChanged() {
            if (control.activeFocus && !control.visible)
                control.focus = false;
        }
        function onDownChanged() {
            if (!control.down) {
                ripple.finish();
                return;
            }
            const x = Math.max(0, Math.min(control.pressX - surface.x, surface.width));
            const y = Math.max(0, Math.min(control.pressY - surface.y, surface.height));
            ripple.startAt(x, y);
        }
    }

    Keys.onPressed: event => {
        if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter)
            return;
        event.accepted = true;
        if (!event.isAutoRepeat && control.enabled && control.visible && valid)
            control.click();
    }
    Keys.onReleased: event => {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
            event.accepted = true;
    }

    Behavior on radius {
        NumberAnimation {
            duration: Appearance.animation.expressiveFastSpatial.duration
            easing.type: Appearance.animation.expressiveFastSpatial.type
            easing.bezierCurve: Appearance.animation.expressiveFastSpatial.bezierCurve
        }
    }
    Behavior on color {
        ColorAnimation {
            duration: Appearance.animation.expressiveEffects.duration
            easing.type: Appearance.animation.expressiveEffects.type
            easing.bezierCurve: Appearance.animation.expressiveEffects.bezierCurve
        }
    }

    Rectangle {
        objectName: surface.objectName + "Focus"
        visible: control.enabled && control.visualFocus
        anchors.fill: parent
        anchors.margins: -surface.tokens.focusOffset - border.width
        color: "transparent"
        radius: surface.radius - anchors.margins
        border.width: surface.tokens.focusThickness
        border.color: surface.focusIndicatorColor
    }

    StateLayer {
        objectName: surface.objectName + "State"
        anchors.fill: parent
        layerRadius: surface.radius
        visible: !ripple.active && control.enabled
        hovered: control.hovered
        focused: control.visualFocus
        color: surface.stateLayerColor
    }

    RippleEffect {
        id: ripple
        objectName: surface.objectName + "Ripple"
        anchors.fill: parent
        enabled: control.enabled && surface.valid && control.visible
        color: surface.rippleColor
        shapeRadius: surface.radius
    }
}
