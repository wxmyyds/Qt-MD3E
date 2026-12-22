import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Color
import MD3E.Theme

FocusScope {
    id: root

    required property bool selected
    required property var onClick
    property QtObject interactionSource: null
    readonly property QtObject _spec: Appearance.radioButton
    component RadioColors: QtObject {
        property color selectedColor: Appearance.radioButton.selectedColor
        property color unselectedColor: Appearance.radioButton.unselectedColor
        readonly property color _disabled: ColorScheme.applyAlpha(Appearance.radioButton.disabledColor,
            Appearance.radioButton.disabledOpacity)
        property color disabledSelectedColor: _disabled
        property color disabledUnselectedColor: _disabled
    }
    readonly property RadioColors colors: RadioColors {}

    readonly property bool _interactive: typeof onClick === "function"
    readonly property bool _available: _interactive && enabled && visible
    readonly property bool _hovered: enabled && visible && (_interactive ? input.hovered : !!interactionSource?.hovered)
    readonly property bool _focused: enabled && visible && (_interactive ? input.visualFocus : !!interactionSource?.focused)
    readonly property bool _pressed: enabled && visible && (_interactive ? input.down : !!interactionSource?.pressed)
    readonly property var _options: parent && _interactive
        ? Array.from(parent.children).filter(item => item instanceof RadioButton && item._available) : []
    readonly property bool _hasSelection: _options.some(item => item.selected)
    property bool _ready: false
    Component.onCompleted: _ready = true

    implicitWidth: _interactive ? _spec.minimumTarget : _spec.iconSize + 2 * _spec.iconPadding
    implicitHeight: implicitWidth
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    Accessible.ignored: true

    // The host owns selection. Siblings share only their keyboard traversal order.
    function _navigate(step) {
        const n = _options.length;
        if (n < 2) return;
        const next = _options[(_options.indexOf(root) + step + n) % n];
        next._focusOption(step > 0 ? Qt.TabFocusReason : Qt.BacktabFocusReason);
        if (!next.selected) next.onClick();
    }
    function _focusOption(reason) {
        input.forceActiveFocus(reason);
        input.focusReason = reason;
    }
    function _leave(forward) {
        const edge = forward ? _options[_options.length - 1] : _options[0];
        const target = edge._nextOutside(forward);
        if (target) target.forceActiveFocus(forward ? Qt.TabFocusReason : Qt.BacktabFocusReason);
    }
    function _nextOutside(forward) { return input.nextItemInFocusChain(forward); }

    T.AbstractButton {
        id: input
        objectName: "radioInput"
        anchors.fill: parent
        visible: root._interactive
        focus: visible && enabled
        hoverEnabled: true
        focusPolicy: root.selected || !root._hasSelection ? Qt.StrongFocus : Qt.ClickFocus
        Accessible.role: Accessible.RadioButton
        Accessible.name: root.Accessible.name
        Accessible.checkable: true
        Accessible.checked: root.selected
        Accessible.ignored: !root._interactive
        onClicked: if (root._available) root.onClick()
        Keys.onPressed: event => {
            const key = event.key;
            if (key === Qt.Key_Tab || key === Qt.Key_Backtab) {
                event.accepted = true;
                root._leave(key === Qt.Key_Tab && !(event.modifiers & Qt.ShiftModifier));
            } else if (key === Qt.Key_Up || key === Qt.Key_Down || key === Qt.Key_Left || key === Qt.Key_Right) {
                event.accepted = true;
                const forward = key === Qt.Key_Down || (key !== Qt.Key_Up && (key === Qt.Key_Right) !== mirrored);
                root._navigate(forward ? 1 : -1);
            } else if (key === Qt.Key_Space && root.selected) {
                event.accepted = true;
            }
        }
    }

    // A hoisted source observes this input, or supplies the parent row's interactions.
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
    StateLayer {
        id: layer
        objectName: "radioState"
        anchors.centerIn: parent
        width: root._spec.stateLayerSize
        height: width
        layerRadius: width / 2
        hovered: root._hovered
        focused: root._focused
        color: root.selected ? root.colors.selectedColor : root._spec.interactionColor
        visible: !ripple.active
    }
    RippleEffect {
        id: ripple
        objectName: "radioRipple"
        anchors.fill: parent
        bounded: false
        radius: layer.width / 2
        enabled: root.enabled && root.visible
    }
    on_PressedChanged: {
        if (_pressed) {
            ripple.color = selected ? _spec.interactionColor : colors.selectedColor;
            ripple.startAt(width / 2, height / 2);
        } else {
            ripple.finish();
        }
    }
    Rectangle {
        objectName: "radioFocus"
        anchors.centerIn: parent
        width: ring.width + 2 * (root._spec.focusOffset + border.width)
        height: width
        radius: width / 2
        color: "transparent"
        border.color: root._spec.focusIndicatorColor
        border.width: root._spec.focusThickness
        visible: root._focused
        antialiasing: true
    }
    Rectangle {
        id: ring
        objectName: "radioRing"
        anchors.centerIn: parent
        width: root._spec.iconSize
        height: width
        radius: width / 2
        color: "transparent"
        antialiasing: true
        border.width: root._spec.strokeWidth
        border.color: root.enabled ? activeColor
            : root.selected ? root.colors.disabledSelectedColor : root.colors.disabledUnselectedColor
        property color activeColor: root.selected ? root.colors.selectedColor
            : root._hovered || root._focused || root._pressed ? root._spec.interactionColor : root.colors.unselectedColor
        Behavior on activeColor {
            enabled: root._ready && root.enabled && root.visible
            ColorAnimation {
                duration: root._spec.colorMotion.duration
                easing.type: root._spec.colorMotion.type
                easing.bezierCurve: root._spec.colorMotion.bezierCurve
            }
        }
        Rectangle {
            objectName: "radioDot"
            anchors.centerIn: parent
            width: Math.max(0, diameter)
            height: width
            radius: width / 2
            antialiasing: true
            color: ring.border.color
            property real diameter: root.selected ? root._spec.dotSize : 0
            Behavior on diameter {
                enabled: root._ready && root.visible
                NumberAnimation {
                    duration: root._spec.dotMotion.duration
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: root._spec.dotMotion.curve
                }
            }
        }
    }
}
