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

    // Context belongs to the toolbar, while explicit button color overrides remain intact.
    readonly property QtObject toolbar: {
        for (let p = control.parent; p; p = p.parent)
            if ("_toolbarPalette" in p) return p._toolbarPalette;
        return null;
    }
    readonly property real focusOutset: control.visualFocus ? tokens.focusOffset + tokens.focusThickness : 0
    readonly property var group: control.parent instanceof ButtonGroup ? control.parent : null
    readonly property var slot: group ? group.slots[group.members.indexOf(control)] : null
    property bool animateSurface: true
    property bool active: false
    property real preferredWidth: control.implicitWidth
    property real minimumContentWidth: control.contentItem.implicitWidth
    property real pressure: group && !group.connected && control.down && control.enabled && control.visible ? 1 : 0

    Binding { target: surface.control; property: "size"; when: !!surface.group; value: surface.group?.size }
    Binding { target: surface.control; property: "shape"; when: !!surface.group; value: surface.group?.shape }
    Binding { target: surface.control; property: "checkable"; when: !!surface.group && surface.group.selectionMode !== "independent"; value: true }
    Binding { target: surface.control; property: "width"; when: !!surface.slot; value: surface.slot?.width }
    Binding { target: surface.control; property: "x"; when: !!surface.slot; value: surface.slot?.x }
    Binding { target: surface.control; property: "y"; when: !!surface.slot; value: (surface.group?.height - surface.control.height) / 2 }
    Binding { target: surface.control; property: "z"; when: !!surface.group && surface.control.visualFocus; value: 1 }

    Binding {
        target: surface.control
        property: "enabled"
        when: !surface.valid || (!!surface.group && !surface.group.valid)
        value: false
    }

    onValidChanged: if (group) group.reconcile()

    Connections {
        target: surface.control
        function onCheckedChanged() {
            if (surface.group)
                surface.group.reconcile(surface.control);
        }
        function onEnabledChanged() {
            if (surface.group && surface.control.enabled)
                surface.group.reconcile();
        }
        function onVisibleChanged() {
            if (surface.group && surface.control.visible)
                surface.group.reconcile();
            if (!surface.control.visible && surface.control.focus)
                surface.control.focus = false;
        }
        function onActiveFocusChanged() {
            if (surface.control.activeFocus && !surface.control.visible)
                surface.control.focus = false;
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
        if (group && [Qt.Key_Left, Qt.Key_Right, Qt.Key_Up, Qt.Key_Down].includes(event.key)) {
            event.accepted = true;
            group.navigate(control, event.key);
            return;
        }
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

    function corner(outer) {
        if (!slot || !group.connected)
            return surface.radius;
        if (outer && group.shape === "round")
            return height / 2;
        if (control.enabled && control.down)
            return group.sizeToken.pressed;
        return control.checked ? height / 2 : group.sizeToken.inner;
    }

    component Spatial: NumberAnimation {
        duration: Appearance.animation.expressiveFastSpatial.duration
        easing.type: Appearance.animation.expressiveFastSpatial.type
        easing.bezierCurve: Appearance.animation.expressiveFastSpatial.bezierCurve
    }
    property real leftCorner: corner(slot?.left)
    property real rightCorner: corner(slot?.right)
    topLeftRadius: Math.max(0, Math.min(leftCorner, width / 2, height / 2))
    bottomLeftRadius: topLeftRadius
    topRightRadius: Math.max(0, Math.min(rightCorner, width / 2, height / 2))
    bottomRightRadius: topRightRadius
    Behavior on leftCorner { enabled: surface.animateSurface; Spatial {} }
    Behavior on rightCorner { enabled: surface.animateSurface; Spatial {} }
    Behavior on pressure { Spatial {} }
    Behavior on color {
        enabled: surface.animateSurface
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
        anchors.margins: -surface.focusOutset
        color: "transparent"
        radius: surface.radius - anchors.margins
        topLeftRadius: surface.topLeftRadius - anchors.margins
        bottomLeftRadius: topLeftRadius
        topRightRadius: surface.topRightRadius - anchors.margins
        bottomRightRadius: topRightRadius
        border.width: surface.tokens.focusThickness
        border.color: surface.focusIndicatorColor
    }

    StateLayer {
        objectName: surface.objectName + "State"
        anchors.fill: parent
        layerRadius: surface.radius
        leftRadius: surface.topLeftRadius
        rightRadius: surface.topRightRadius
        visible: !ripple.active && control.enabled
        hovered: control.hovered
        pressed: surface.active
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
        leftRadius: surface.topLeftRadius
        rightRadius: surface.topRightRadius
    }
}
