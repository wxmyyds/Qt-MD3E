pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Theme

FocusScope {
    id: root

    required property bool checked
    required property var onCheckedChange
    property Component thumbContent: null
    property SwitchColors colors: SwitchColors {}
    property QtObject interactionSource: null

    readonly property QtObject _spec: Appearance.switchControl
    readonly property bool _interactive: typeof onCheckedChange === "function"
    readonly property bool _hovered: enabled && visible && (_interactive ? input.hovered : !!interactionSource?.hovered)
    readonly property bool _focused: enabled && visible && (_interactive ? input.visualFocus : !!interactionSource?.focused)
    readonly property bool _pressed: enabled && visible && (_interactive ? input.down : !!interactionSource?.pressed)
    readonly property bool _active: _hovered || _focused || _pressed
    property bool _ready: false
    Component.onCompleted: {
        handle.position = handle.targetPosition;
        handle.diameter = handle.targetDiameter;
        _ready = true;
    }

    implicitWidth: _interactive ? Math.max(_spec.minimumTarget, _spec.trackWidth) : _spec.trackWidth
    implicitHeight: _interactive ? Math.max(_spec.minimumTarget, _spec.trackHeight) : _spec.trackHeight
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    Accessible.ignored: true
    LayoutMirroring.childrenInherit: true

    T.Switch {
        id: input
        objectName: "switchInput"
        anchors.fill: parent
        visible: root._interactive
        focus: visible && enabled
        focusPolicy: Qt.StrongFocus
        hoverEnabled: true
        checked: root.checked
        Accessible.name: root.Accessible.name
        Accessible.ignored: !root._interactive
        Accessible.checkable: true
        Accessible.checked: root.checked
        indicator: Item {
            anchors.centerIn: parent
            width: track.width
            height: track.height
        }
        HoverHandler { cursorShape: Qt.PointingHandCursor }
        PointHandler {
            onActiveChanged: if (active) input.focusReason = Qt.MouseFocusReason
        }
        // Qt may retain position after cancellation. A new drag to that same
        // coordinate won't emit positionChanged, so track the current gesture.
        property real startX: 0
        property bool dragging: false
        onPressedChanged: {
            if (pressed) startX = pressX;
            else dragging = false;
        }
        onPressXChanged: {
            if (pressed && Math.abs(pressX - startX) > Qt.styleHints.startDragDistance)
                dragging = true;
        }
        onToggled: {
            if (checked !== root.checked && root._interactive) root.onCheckedChange(checked);
            // A host can reject or defer the request. Never commit on its behalf.
            if (checked !== root.checked) checked = Qt.binding(() => root.checked);
        }
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                focusReason = Qt.TabFocusReason;
            if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter) return;
            event.accepted = true;
            if (!event.isAutoRepeat) click();
        }
    }
    Binding {
        when: root._interactive && root.interactionSource !== null
        target: root.interactionSource
        property: "hovered"
        value: root._hovered
    }
    Binding {
        when: root._interactive && root.interactionSource !== null
        target: root.interactionSource
        property: "focused"
        value: root._focused
    }
    Binding {
        when: root._interactive && root.interactionSource !== null
        target: root.interactionSource
        property: "pressed"
        value: root._pressed
    }

    component Spatial: NumberAnimation {
        duration: root._spec.spatialMotion.duration
        function move(value, snap) {
            stop();
            if (snap || !root._animate) {
                target[property] = value;
            } else {
                to = value;
                start();
            }
        }
        easing.type: Easing.BezierSpline
        easing.bezierCurve: root._spec.spatialMotion.curve
    }
    component Fade: ColorAnimation {
        duration: root._spec.colorMotion.duration
        easing.type: root._spec.colorMotion.type
        easing.bezierCurve: root._spec.colorMotion.bezierCurve
    }
    readonly property bool _animate: _ready && visible && enabled
    Rectangle {
        id: track
        objectName: "switchTrack"
        width: root._spec.trackWidth
        height: root._spec.trackHeight
        anchors.centerIn: parent
        radius: height / 2
        antialiasing: true
        property color fill: root.checked ? root.colors.checkedTrackColor : root.colors.uncheckedTrackColor
        property color outline: root.checked ? root.colors.checkedBorderColor : root.colors.uncheckedBorderColor
        color: root.enabled ? fill : root.checked ? root.colors.disabledCheckedTrackColor : root.colors.disabledUncheckedTrackColor
        Behavior on fill { enabled: root._animate; Fade {} }
        Behavior on outline { enabled: root._animate; Fade {} }

        // A translucent Rectangle border replaces the fill at the edge. Paint it over
        // the full track instead so the backdrop never shows through during a fade.
        Rectangle {
            objectName: "switchOutline"
            anchors.fill: parent
            color: "transparent"
            radius: track.radius
            antialiasing: true
            border.width: root._spec.outlineWidth
            border.color: root.enabled ? track.outline : root.checked ? root.colors.disabledCheckedBorderColor : root.colors.disabledUncheckedBorderColor
        }

        Rectangle {
            objectName: "switchFocus"
            anchors.centerIn: parent
            width: track.width + 2 * (root._spec.focusOffset + border.width)
            height: track.height + 2 * (root._spec.focusOffset + border.width)
            radius: height / 2
            color: "transparent"
            border.width: root._spec.focusThickness
            border.color: root._spec.focusIndicatorColor
            visible: root._focused
            antialiasing: true
        }
        Item {
            id: handle
            readonly property real targetPosition: input.dragging ? input.position : root.checked ? 1 : 0
            readonly property real targetDiameter: root._pressed ? root._spec.pressedSize : icon.item ? root._spec.iconHandleSize
                : root.checked ? root._spec.checkedSize : root._spec.uncheckedSize
            property real position
            property real diameter
            Spatial { id: slide; target: handle; property: "position" }
            Spatial { id: resize; target: handle; property: "diameter" }
            onTargetPositionChanged: if (root._ready) slide.move(targetPosition, input.dragging)
            onTargetDiameterChanged: if (root._ready) resize.move(targetDiameter, !root._interactive)
            readonly property real center: track.height / 2 + (track.width - track.height) * position
            x: (input.mirrored ? track.width - center : center) - width / 2
            y: (track.height - height) / 2
            width: root._spec.stateLayerSize
            height: width
            StateLayer {
                id: layer
                objectName: "switchState"
                anchors.fill: parent
                layerRadius: width / 2
                hovered: root._hovered
                focused: root._focused
                color: root.checked ? root.colors.checkedTrackColor : root._spec.uncheckedStateLayerColor
            }
            RippleEffect {
                id: ripple
                objectName: "switchRipple"
                anchors.fill: parent
                bounded: false
                radius: width / 2
                color: layer.color
                enabled: root.enabled && root.visible
            }
            Rectangle {
                id: thumb
                objectName: "switchThumb"
                anchors.centerIn: parent
                anchors.alignWhenCentered: false
                width: handle.diameter
                height: width
                radius: width / 2
                antialiasing: true
                readonly property bool _customThumb: root.checked
                    ? !Qt.colorEqual(root.colors.checkedThumbColor, root._spec.checkedThumbColor)
                    : !Qt.colorEqual(root.colors.uncheckedThumbColor, root._spec.uncheckedThumbColor)
                property color fill: (root._active && !_customThumb)
                    ? (root.checked ? root._spec.checkedActiveThumbColor : root._spec.uncheckedActiveThumbColor)
                    : (root.checked ? root.colors.checkedThumbColor : root.colors.uncheckedThumbColor)
                color: root.enabled ? fill : root.checked ? root.colors.disabledCheckedThumbColor : root.colors.disabledUncheckedThumbColor
                Behavior on fill { enabled: root._animate; Fade {} }
                Loader {
                    id: icon
                    anchors.centerIn: parent
                    anchors.alignWhenCentered: false
                    sourceComponent: root.thumbContent
                    width: root._spec.iconSize
                    height: width
                    property color fill: root.checked ? root.colors.checkedIconColor : root.colors.uncheckedIconColor
                    readonly property color tint: root.enabled ? fill : root.checked ? root.colors.disabledCheckedIconColor : root.colors.disabledUncheckedIconColor
                    Behavior on fill { enabled: root._animate; Fade {} }
                    onLoaded: {
                        item.Accessible.ignored = true;
                        if ("iconSize" in item) item.iconSize = Qt.binding(() => icon.width);
                        if ("color" in item) item.color = Qt.binding(() => icon.tint);
                    }
                }
            }
        }
    }
    on_AnimateChanged: if (_ready && !_animate) {
        slide.move(handle.targetPosition, true);
        resize.move(handle.targetDiameter, true);
    }
    on_PressedChanged: {
        if (_pressed) ripple.startAt(ripple.width / 2, ripple.height / 2);
        else ripple.finish();
    }
}
