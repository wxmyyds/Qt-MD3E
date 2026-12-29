import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Theme

FocusScope {
    id: root

    property int _toggleState: ToggleableState.Off
    property var _activate: null
    property CheckboxColors colors: CheckboxDefaults.colors()
    property QtObject interactionSource: null
    property real checkmarkStrokeWidth: CheckboxDefaults.strokeWidth
    property real outlineStrokeWidth: CheckboxDefaults.strokeWidth

    readonly property QtObject _spec: Appearance.checkBox
    readonly property bool _interactive: typeof _activate === "function"
    readonly property bool _selected: _toggleState === ToggleableState.On || _toggleState === ToggleableState.Indeterminate
    readonly property bool _indeterminate: _toggleState === ToggleableState.Indeterminate
    readonly property bool _hovered: enabled && visible && (_interactive ? input.hovered : !!interactionSource?.hovered)
    readonly property bool _focused: enabled && visible && (_interactive ? input.visualFocus : !!interactionSource?.focused)
    readonly property bool _pressed: enabled && visible && (_interactive ? input.down : !!interactionSource?.pressed)
    property bool _ready: false
    Component.onCompleted: _ready = true

    implicitWidth: _interactive ? _spec.minimumTarget : _spec.size + 4
    implicitHeight: implicitWidth
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    Accessible.ignored: true

    readonly property color _boxColor: {
        if (!enabled) {
            if (_indeterminate) return colors.disabledIndeterminateBoxColor;
            return _selected ? colors.disabledCheckedBoxColor : colors.disabledUncheckedBoxColor;
        }
        return _selected ? colors.checkedBoxColor : colors.uncheckedBoxColor;
    }

    readonly property color _borderColor: {
        if (!enabled) {
            if (_indeterminate) return colors.disabledIndeterminateBorderColor;
            return _selected ? colors.disabledBorderColor : colors.disabledUncheckedBorderColor;
        }
        if (_selected) return colors.checkedBorderColor;
        if ((_hovered || _focused || _pressed) && Qt.colorEqual(colors.uncheckedBorderColor, Theme.colors.onSurfaceVariant))
            return Theme.colors.onSurface;
        return colors.uncheckedBorderColor;
    }

    readonly property color _markColor: !enabled ? Theme.colors.surface
        : _selected ? colors.checkedCheckmarkColor : colors.uncheckedCheckmarkColor

    readonly property color _stateColor: _selected ? colors.checkedBoxColor : Theme.colors.onSurface

    T.AbstractButton {
        id: input
        objectName: "checkboxInput"
        anchors.fill: parent
        visible: root._interactive
        enabled: root._interactive && root.enabled
        focus: visible && enabled
        hoverEnabled: true
        focusPolicy: Qt.StrongFocus
        Accessible.role: Accessible.CheckBox
        Accessible.name: root.Accessible.name
        Accessible.checkable: true
        Accessible.checked: root._toggleState === ToggleableState.On
        Accessible.checkStateMixed: root._indeterminate
        Accessible.ignored: !root._interactive
        HoverHandler { enabled: root._interactive; cursorShape: Qt.PointingHandCursor }
        PointHandler {
            enabled: root._interactive
            onActiveChanged: if (active) input.focusReason = Qt.MouseFocusReason
        }
        onClicked: if (root._interactive) root._activate()
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                input.focusReason = Qt.TabFocusReason;
            if (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter) return;
            event.accepted = true;
            if (!event.isAutoRepeat) input.click();
        }
    }

    Binding { target: root.interactionSource; when: root._interactive && !!target; property: "hovered"; value: root._hovered }
    Binding { target: root.interactionSource; when: root._interactive && !!target; property: "focused"; value: root._focused }
    Binding { target: root.interactionSource; when: root._interactive && !!target; property: "pressed"; value: root._pressed }

    StateLayer {
        id: layer
        objectName: "checkboxState"
        anchors.centerIn: parent
        width: root._spec.stateLayerSize
        height: width
        layerRadius: width / 2
        hovered: root._hovered
        focused: root._focused
        color: root._stateColor
    }

    RippleEffect {
        id: ripple
        objectName: "checkboxRipple"
        anchors.centerIn: parent
        width: root._spec.stateLayerSize
        height: width
        bounded: false
        radius: width / 2
        enabled: root.enabled && root.visible
        color: root._selected ? Theme.colors.onSurface : root.colors.checkedBoxColor
    }

    on_PressedChanged: {
        if (_pressed) ripple.startAt(ripple.width / 2, ripple.height / 2);
        else ripple.finish();
    }

    Rectangle {
        objectName: "checkboxFocus"
        anchors.centerIn: parent
        width: box.width + 2 * (root._spec.focusOffset + border.width)
        height: width
        radius: root._spec.radius + root._spec.focusOffset + border.width
        color: "transparent"
        border.color: Theme.colors.secondary
        border.width: root._spec.focusThickness
        visible: root._focused
        antialiasing: true
    }

    Rectangle {
        id: box
        objectName: "checkboxBox"
        anchors.centerIn: parent
        width: root._spec.size
        height: width
        radius: root._spec.radius
        color: root._boxColor
        border.width: root._selected ? 0 : root.outlineStrokeWidth
        border.color: root._borderColor
        antialiasing: true

        Behavior on color {
            enabled: root._ready && root.enabled && root.visible
            ColorAnimation {
                duration: root._spec.transitionDuration
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Appearance.curves.expressiveFastEffects
            }
        }

        Canvas {
            id: markCanvas
            objectName: "checkboxMark"
            anchors.fill: parent
            antialiasing: true
            opacity: root._selected ? 1 : 0
            property real tick: root._indeterminate ? 0 : 1
            property color stroke: root._markColor
            property real strokeW: root.checkmarkStrokeWidth
            Behavior on tick { enabled: root._ready && root.visible; MarkMotion {} }
            Behavior on opacity { enabled: root._ready && root.visible; MarkMotion {} }
            onTickChanged: requestPaint()
            onStrokeChanged: requestPaint()
            onStrokeWChanged: requestPaint()
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
                const ctx = getContext("2d");
                ctx.reset();
                ctx.clearRect(0, 0, width, height);
                ctx.lineWidth = strokeW;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.strokeStyle = stroke;
                ctx.beginPath();
                ctx.moveTo(width * (4 - tick * 0.5) / 18, height / 2);
                ctx.lineTo(width * (9 - 2 * tick) / 18, height * (9 + 4 * tick) / 18);
                ctx.lineTo(width * (14 + tick * 0.5) / 18, height * (9 - 4 * tick) / 18);
                ctx.stroke();
            }
        }
    }

    component MarkMotion: NumberAnimation {
        duration: root._spec.transitionDuration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Appearance.curves.expressiveFastEffects
    }
}
