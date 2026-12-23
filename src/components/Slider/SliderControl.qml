import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Theme

FocusScope {
    id: root

    required property SliderState state
    property bool vertical: false
    property bool topToBottom: true
    property int sliderSize: SliderDefaults.XSmall
    property SliderColors colors: SliderColors {}
    property bool showValueIndicator: false
    property var valueFormatter: null
    property QtObject interactionSource: null
    property Component thumb: null
    property Component track: null

    signal valueChange(real value)
    signal valueChangeFinished()

    readonly property QtObject _spec: Appearance.slider
    readonly property int _sizeIdx: Math.min(4, Math.max(0, sliderSize))
    readonly property real _trackThickness: _spec.trackHeights[_sizeIdx]
    readonly property real _handleLength: _spec.handleHeights[_sizeIdx]
    readonly property real _outerCorner: _spec.trackCorners[_sizeIdx]
    readonly property real _crossSize: Math.max(_spec.minimumTarget, _handleLength, _trackThickness)
    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property bool _reverse: vertical ? !topToBottom : _rtl

    property bool _pressed: false
    property bool _hovered: false
    readonly property bool _visualFocus: enabled && focusHost.visualFocus
    property real _dragStartAxis: 0
    property bool _draggingPointer: false

    SliderGeometry { id: geom }

    implicitWidth: vertical ? _crossSize : _spec.defaultLength
    implicitHeight: vertical ? _spec.defaultLength : _crossSize
    Layout.minimumWidth: vertical ? _crossSize : _spec.minimumTarget
    Layout.minimumHeight: vertical ? _spec.minimumTarget : _crossSize

    Accessible.ignored: true

    function _syncStateMeta() {
        if (!state) return;
        state._vertical = vertical;
        state._reverseVertical = !topToBottom;
        state._rtl = _rtl;
        state._focused = focusHost.activeFocus;
        state._visualFocus = _visualFocus;
        state._thumbWidth = thumbSlot.width;
        state._thumbHeight = thumbSlot.height;
        state._updateDimensions(trackSlot.width, trackSlot.height);
    }

    onStateChanged: _syncStateMeta()
    onVerticalChanged: _syncStateMeta()
    onTopToBottomChanged: _syncStateMeta()
    on_RtlChanged: _syncStateMeta()
    on_VisualFocusChanged: _syncStateMeta()
    onEnabledChanged: {
        if (!enabled) {
            _pressed = false;
            _hovered = false;
            _draggingPointer = false;
            if (state) state._dragging = false;
        }
    }

    function _emitValue(next) {
        state.value = next;
        valueChange(state.value);
    }

    function _axisPos(xPos, yPos) {
        return vertical ? (yPos - trackSlot.y) : (xPos - trackSlot.x);
    }

    Binding {
        when: root.interactionSource !== null
        target: root.interactionSource
        property: "hovered"
        value: root.enabled && root._hovered
    }
    Binding {
        when: root.interactionSource !== null
        target: root.interactionSource
        property: "focused"
        value: root.enabled && root.activeFocus
    }
    Binding {
        when: root.interactionSource !== null
        target: root.interactionSource
        property: "pressed"
        value: root.enabled && (root._pressed || (root.state && root.state.isDragging))
    }

    // Track container inset by half handle thickness so the handle never clips.
    Item {
        id: trackSlot
        objectName: "sliderTrackSlot"
        x: root.vertical ? (root.width - width) / 2 : thumbSlot.width / 2
        y: root.vertical ? thumbSlot.height / 2 : (root.height - height) / 2
        width: root.vertical ? root._trackThickness : Math.max(0, root.width - thumbSlot.width)
        height: root.vertical ? Math.max(0, root.height - thumbSlot.height) : root._trackThickness

        onWidthChanged: root._syncStateMeta()
        onHeightChanged: root._syncStateMeta()

        Loader {
            id: trackLoader
            objectName: "sliderTrackLoader"
            anchors.fill: parent
            sourceComponent: root.track ? root.track : defaultTrack
        }
    }

    Component {
        id: defaultTrack
        SliderTrack {
            sliderState: root.state
            enabled: root.enabled
            sliderSize: root.sliderSize
            colors: root.colors
        }
    }

    readonly property real _thumbAxisLen: vertical ? trackSlot.height : trackSlot.width
    readonly property real _thumbLogical: geom.fractionPosition(
        _thumbAxisLen,
        Math.min(_outerCorner, _trackThickness / 2),
        state ? state.tickFractions : [],
        state ? state.coercedValueAsFraction : 0
    )
    readonly property real _thumbPos: _reverse ? (_thumbAxisLen - _thumbLogical) : _thumbLogical

    Item {
        id: thumbSlot
        objectName: "sliderThumbSlot"
        width: thumbLoader.item ? thumbLoader.item.implicitWidth : (root.vertical ? root._handleLength : root._spec.handleWidth)
        height: thumbLoader.item ? thumbLoader.item.implicitHeight : (root.vertical ? root._spec.handleWidth : root._handleLength)
        x: root.vertical ? (root.width - width) / 2 : (trackSlot.x + root._thumbPos - width / 2)
        y: root.vertical ? (trackSlot.y + root._thumbPos - height / 2) : (root.height - height) / 2

        onWidthChanged: root._syncStateMeta()
        onHeightChanged: root._syncStateMeta()

        Loader {
            id: thumbLoader
            objectName: "sliderThumbLoader"
            anchors.fill: parent
            sourceComponent: root.thumb ? root.thumb : defaultThumb
        }
    }

    Component {
        id: defaultThumb
        SliderThumb {
            vertical: root.vertical
            enabled: root.enabled
            pressed: root._pressed || (!!root.state && root.state.isDragging)
            hovered: root._hovered
            focused: root.activeFocus
            visualFocus: root._visualFocus
            sliderSize: root.sliderSize
            colors: root.colors
        }
    }

    // Optional floating value indicator above the active handle.
    SliderValueIndicator {
        id: valueBubble
        objectName: "sliderValueIndicator"
        z: 10
        shown: root.showValueIndicator && root.enabled && (root._pressed || root._visualFocus || (!!root.state && root.state.isDragging))
        text: {
            if (!root.state) return "";
            if (typeof root.valueFormatter === "function") return String(root.valueFormatter(root.state.value));
            return geom.formatValue(root.state.value, root.state.steps);
        }
        x: thumbSlot.x + (thumbSlot.width - width) / 2
        y: thumbSlot.y - height - root._spec.valueIndicatorGap
    }

    T.Control {
        id: focusHost
        objectName: "sliderFocusHost"
        anchors.fill: parent
        enabled: root.enabled
        focus: true
        focusPolicy: Qt.StrongFocus
        Accessible.role: Accessible.Slider
        Accessible.name: root.Accessible.name
        Accessible.focusable: root.enabled
        Accessible.focused: activeFocus
        onActiveFocusChanged: root._syncStateMeta()

        Keys.onPressed: event => {
            if (!root.enabled || !root.state) return;
            const key = event.key;
            const large = !!(event.modifiers & Qt.ShiftModifier) || key === Qt.Key_PageUp || key === Qt.Key_PageDown;
            const step = root.state._stepDelta(large);
            const lo = Math.min(root.state.valueRangeStart, root.state.valueRangeEnd);
            const hi = Math.max(root.state.valueRangeStart, root.state.valueRangeEnd);
            let next = null;

            if (key === Qt.Key_Home) {
                next = root.state.valueRangeStart;
            } else if (key === Qt.Key_End) {
                next = root.state.valueRangeEnd;
            } else if (root.vertical) {
                const sign = root._reverse ? -1 : 1;
                if (key === Qt.Key_Up || key === Qt.Key_PageUp) {
                    next = Math.min(hi, Math.max(lo, root.state.value - sign * step));
                } else if (key === Qt.Key_Down || key === Qt.Key_PageDown) {
                    next = Math.min(hi, Math.max(lo, root.state.value + sign * step));
                }
            } else {
                const sign = root._reverse ? -1 : 1;
                if (key === Qt.Key_Right || key === Qt.Key_Up) {
                    next = Math.min(hi, Math.max(lo, root.state.value + sign * step));
                } else if (key === Qt.Key_Left || key === Qt.Key_Down) {
                    next = Math.min(hi, Math.max(lo, root.state.value - sign * step));
                } else if (key === Qt.Key_PageUp) {
                    next = Math.min(hi, Math.max(lo, root.state.value + step));
                } else if (key === Qt.Key_PageDown) {
                    next = Math.min(hi, Math.max(lo, root.state.value - step));
                }
            }

            if (next !== null) {
                event.accepted = true;
                focusHost.focusReason = Qt.TabFocusReason;
                const prev = root.state.value;
                root._emitValue(next);
                if (root.state.value !== prev) root.valueChangeFinished();
            }
        }
    }

    MouseArea {
        id: pointer
        objectName: "sliderPointer"
        anchors.fill: parent
        enabled: root.enabled
        hoverEnabled: true
        cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        preventStealing: true

        onEntered: root._hovered = true
        onExited: root._hovered = false

        onPressed: mouse => {
            root._pressed = true;
            focusHost.forceActiveFocus(Qt.MouseFocusReason);
            focusHost.focusReason = Qt.MouseFocusReason;
            root._draggingPointer = true;
            root.state._dragging = true;
            root._dragStartAxis = root._axisPos(mouse.x, mouse.y);
            root.state._pressAt(mouse.x - trackSlot.x, mouse.y - trackSlot.y, root._emitValue);
        }

        onPositionChanged: mouse => {
            if (!root._draggingPointer) return;
            const cur = root._axisPos(mouse.x, mouse.y);
            const delta = cur - root._dragStartAxis;
            root._dragStartAxis = cur;
            root.state._dragBy(delta, root._emitValue);
        }

        onReleased: {
            if (!root._draggingPointer) return;
            root._draggingPointer = false;
            root._pressed = false;
            root.state._dragging = false;
            root.valueChangeFinished();
        }

        onCanceled: {
            root._draggingPointer = false;
            root._pressed = false;
            root.state._dragging = false;
        }
    }

    Component.onCompleted: _syncStateMeta()
}
