import QtQuick
import QtQuick.Layouts
import MD3E.Theme

FocusScope {
    id: root

    required property RangeSliderState state
    property int sliderSize: SliderDefaults.XSmall
    property SliderColors colors: SliderColors {}
    property bool showValueIndicator: false
    property var valueFormatter: null
    property QtObject startThumbInteractionSource: null
    property QtObject endThumbInteractionSource: null
    property Component startThumb: null
    property Component endThumb: null
    property Component track: null

    signal valueChange(real startValue, real endValue)
    signal valueChangeFinished()

    readonly property QtObject _spec: Appearance.slider
    readonly property int _sizeIdx: Math.min(4, Math.max(0, sliderSize))
    readonly property real _trackThickness: _spec.trackHeights[_sizeIdx]
    readonly property real _handleLength: _spec.handleHeights[_sizeIdx]
    readonly property real _outerCorner: _spec.trackCorners[_sizeIdx]
    readonly property real _crossSize: Math.max(_spec.minimumTarget, _handleLength, _trackThickness)
    readonly property bool _rtl: LayoutMirroring.enabled

    property int _activeThumb: -1 // 0 = start, 1 = end, -1 = none
    property bool _startPressed: false
    property bool _endPressed: false
    property bool _startHovered: false
    property bool _endHovered: false
    property bool _startVisualFocus: false
    property bool _endVisualFocus: false
    property real _dragStartX: 0
    property bool _draggingPointer: false

    SliderGeometry { id: geom }

    implicitWidth: _spec.defaultLength
    implicitHeight: _crossSize
    Layout.minimumWidth: _spec.minimumTarget * 2
    Layout.minimumHeight: _crossSize

    Accessible.ignored: true

    function _syncStateMeta() {
        if (!state) return;
        state._rtl = _rtl;
        state._startFocused = startFocus.activeFocus;
        state._endFocused = endFocus.activeFocus;
        state._startVisualFocus = _startVisualFocus;
        state._endVisualFocus = _endVisualFocus;
        state._startThumbWidth = startSlot.width;
        state._startThumbHeight = startSlot.height;
        state._endThumbWidth = endSlot.width;
        state._endThumbHeight = endSlot.height;
        state._updateDimensions(trackSlot.width);
    }

    onStateChanged: _syncStateMeta()
    on_RtlChanged: _syncStateMeta()
    on_StartVisualFocusChanged: _syncStateMeta()
    on_EndVisualFocusChanged: _syncStateMeta()
    onEnabledChanged: {
        if (!enabled) {
            _activeThumb = -1;
            _startPressed = false;
            _endPressed = false;
            _startHovered = false;
            _endHovered = false;
            _startVisualFocus = false;
            _endVisualFocus = false;
            _draggingPointer = false;
            if (state) state._dragging = false;
        }
    }

    function _emitRange(nextStart, nextEnd) {
        state.startValue = nextStart;
        state.endValue = nextEnd;
        valueChange(state.startValue, state.endValue);
    }

    Binding {
        when: root.startThumbInteractionSource !== null
        target: root.startThumbInteractionSource
        property: "hovered"
        value: root.enabled && root._startHovered
    }
    Binding {
        when: root.startThumbInteractionSource !== null
        target: root.startThumbInteractionSource
        property: "focused"
        value: root.enabled && startFocus.activeFocus
    }
    Binding {
        when: root.startThumbInteractionSource !== null
        target: root.startThumbInteractionSource
        property: "pressed"
        value: root.enabled && root._startPressed
    }
    Binding {
        when: root.endThumbInteractionSource !== null
        target: root.endThumbInteractionSource
        property: "hovered"
        value: root.enabled && root._endHovered
    }
    Binding {
        when: root.endThumbInteractionSource !== null
        target: root.endThumbInteractionSource
        property: "focused"
        value: root.enabled && endFocus.activeFocus
    }
    Binding {
        when: root.endThumbInteractionSource !== null
        target: root.endThumbInteractionSource
        property: "pressed"
        value: root.enabled && root._endPressed
    }

    Item {
        id: trackSlot
        objectName: "rangeTrackSlot"
        x: startSlot.width / 2
        y: (root.height - height) / 2
        width: Math.max(0, root.width - (startSlot.width + endSlot.width) / 2)
        height: root._trackThickness

        onWidthChanged: root._syncStateMeta()

        Loader {
            id: trackLoader
            objectName: "rangeTrackLoader"
            anchors.fill: parent
            sourceComponent: root.track ? root.track : defaultTrack
        }
    }

    Component {
        id: defaultTrack
        SliderTrack {
            rangeSliderState: root.state
            enabled: root.enabled
            sliderSize: root.sliderSize
            colors: root.colors
        }
    }

    readonly property real _startLogical: geom.fractionPosition(
        trackSlot.width,
        Math.min(_outerCorner, _trackThickness / 2),
        state ? state.tickFractions : [],
        state ? state.coercedStartValueAsFraction : 0
    )
    readonly property real _endLogical: geom.fractionPosition(
        trackSlot.width,
        Math.min(_outerCorner, _trackThickness / 2),
        state ? state.tickFractions : [],
        state ? state.coercedEndValueAsFraction : 1
    )
    readonly property real _startPos: _rtl ? (trackSlot.width - _startLogical) : _startLogical
    readonly property real _endPos: _rtl ? (trackSlot.width - _endLogical) : _endLogical

    // Start thumb focus host and visual slot.
    Item {
        id: startFocus
        objectName: "rangeStartThumb"
        x: trackSlot.x + root._startPos - width / 2
        y: (root.height - height) / 2
        width: Math.max(root._spec.minimumTarget, startSlot.width)
        height: root._crossSize
        activeFocusOnTab: root.enabled
        focus: true
        Accessible.role: Accessible.Slider
        Accessible.name: root.Accessible.name ? (root.Accessible.name + " start") : "Range start"
        Accessible.focusable: root.enabled
        Accessible.focused: activeFocus

        onActiveFocusChanged: {
            if (!activeFocus) root._startVisualFocus = false;
            else if (!root._startPressed) root._startVisualFocus = true;
            root._syncStateMeta();
        }

        Keys.onPressed: event => {
            if (!root.enabled || !root.state) return;
            const key = event.key;
            const large = !!(event.modifiers & Qt.ShiftModifier) || key === Qt.Key_PageUp || key === Qt.Key_PageDown;
            const step = root.state._stepDelta(large);
            const sign = root._rtl ? -1 : 1;
            let next = null;
            if (key === Qt.Key_Home) next = root.state.valueRangeStart;
            else if (key === Qt.Key_End) next = root.state.endValue;
            else if (key === Qt.Key_Right || key === Qt.Key_Up) next = root.state.startValue + sign * step;
            else if (key === Qt.Key_Left || key === Qt.Key_Down) next = root.state.startValue - sign * step;
            else if (key === Qt.Key_PageUp) next = root.state.startValue + step;
            else if (key === Qt.Key_PageDown) next = root.state.startValue - step;
            if (next !== null) {
                event.accepted = true;
                root._startVisualFocus = true;
                const prev = root.state.startValue;
                const clamped = Math.min(root.state.endValue, Math.max(root.state.valueRangeStart, next));
                root._emitRange(clamped, root.state.endValue);
                if (root.state.startValue !== prev) root.valueChangeFinished();
            }
        }
    }

    Item {
        id: startSlot
        objectName: "rangeStartSlot"
        width: startLoader.item ? startLoader.item.implicitWidth : root._spec.handleWidth
        height: startLoader.item ? startLoader.item.implicitHeight : root._handleLength
        x: trackSlot.x + root._startPos - width / 2
        y: (root.height - height) / 2
        z: root._activeThumb === 0 ? 3 : 2

        onWidthChanged: root._syncStateMeta()
        onHeightChanged: root._syncStateMeta()

        Loader {
            id: startLoader
            anchors.fill: parent
            sourceComponent: root.startThumb ? root.startThumb : defaultStartThumb
        }
    }

    Component {
        id: defaultStartThumb
        SliderThumb {
            vertical: false
            enabled: root.enabled
            pressed: root._startPressed
            hovered: root._startHovered
            focused: startFocus.activeFocus
            visualFocus: root._startVisualFocus
            sliderSize: root.sliderSize
            colors: root.colors
        }
    }

    // End thumb focus host and visual slot.
    Item {
        id: endFocus
        objectName: "rangeEndThumb"
        x: trackSlot.x + root._endPos - width / 2
        y: (root.height - height) / 2
        width: Math.max(root._spec.minimumTarget, endSlot.width)
        height: root._crossSize
        activeFocusOnTab: root.enabled
        Accessible.role: Accessible.Slider
        Accessible.name: root.Accessible.name ? (root.Accessible.name + " end") : "Range end"
        Accessible.focusable: root.enabled
        Accessible.focused: activeFocus

        onActiveFocusChanged: {
            if (!activeFocus) root._endVisualFocus = false;
            else if (!root._endPressed) root._endVisualFocus = true;
            root._syncStateMeta();
        }

        Keys.onPressed: event => {
            if (!root.enabled || !root.state) return;
            const key = event.key;
            const large = !!(event.modifiers & Qt.ShiftModifier) || key === Qt.Key_PageUp || key === Qt.Key_PageDown;
            const step = root.state._stepDelta(large);
            const sign = root._rtl ? -1 : 1;
            let next = null;
            if (key === Qt.Key_Home) next = root.state.startValue;
            else if (key === Qt.Key_End) next = root.state.valueRangeEnd;
            else if (key === Qt.Key_Right || key === Qt.Key_Up) next = root.state.endValue + sign * step;
            else if (key === Qt.Key_Left || key === Qt.Key_Down) next = root.state.endValue - sign * step;
            else if (key === Qt.Key_PageUp) next = root.state.endValue + step;
            else if (key === Qt.Key_PageDown) next = root.state.endValue - step;
            if (next !== null) {
                event.accepted = true;
                root._endVisualFocus = true;
                const prev = root.state.endValue;
                const clamped = Math.min(root.state.valueRangeEnd, Math.max(root.state.startValue, next));
                root._emitRange(root.state.startValue, clamped);
                if (root.state.endValue !== prev) root.valueChangeFinished();
            }
        }
    }

    Item {
        id: endSlot
        objectName: "rangeEndSlot"
        width: endLoader.item ? endLoader.item.implicitWidth : root._spec.handleWidth
        height: endLoader.item ? endLoader.item.implicitHeight : root._handleLength
        x: trackSlot.x + root._endPos - width / 2
        y: (root.height - height) / 2
        z: root._activeThumb === 1 ? 3 : 2

        onWidthChanged: root._syncStateMeta()
        onHeightChanged: root._syncStateMeta()

        Loader {
            id: endLoader
            anchors.fill: parent
            sourceComponent: root.endThumb ? root.endThumb : defaultEndThumb
        }
    }

    Component {
        id: defaultEndThumb
        SliderThumb {
            vertical: false
            enabled: root.enabled
            pressed: root._endPressed
            hovered: root._endHovered
            focused: endFocus.activeFocus
            visualFocus: root._endVisualFocus
            sliderSize: root.sliderSize
            colors: root.colors
        }
    }

    // M3: For range sliders, only one value indicator appears at a time.
    readonly property int _indicatorThumb: {
        if (!showValueIndicator || !enabled) return -1;
        if (_startPressed) return 0;
        if (_endPressed) return 1;
        if (_startVisualFocus) return 0;
        if (_endVisualFocus) return 1;
        return -1;
    }

    SliderValueIndicator {
        id: valueBubble
        objectName: "rangeValueIndicator"
        z: 10
        shown: root._indicatorThumb >= 0
        text: {
            if (!root.state || root._indicatorThumb < 0) return "";
            const val = root._indicatorThumb === 0 ? root.state.startValue : root.state.endValue;
            if (typeof root.valueFormatter === "function") return String(root.valueFormatter(val));
            return geom.formatValue(val, root.state.steps);
        }
        readonly property Item targetSlot: root._indicatorThumb === 0 ? startSlot : endSlot
        x: targetSlot.x + (targetSlot.width - width) / 2
        y: targetSlot.y - height - root._spec.valueIndicatorGap
    }

    MouseArea {
        id: pointer
        objectName: "rangePointer"
        anchors.fill: parent
        enabled: root.enabled
        hoverEnabled: true
        cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        preventStealing: true

        onPositionChanged: mouse => {
            if (!root._draggingPointer) {
                const trackX = mouse.x - trackSlot.x;
                const dStart = Math.abs(trackX - root._startPos);
                const dEnd = Math.abs(trackX - root._endPos);
                root._startHovered = dStart <= dEnd;
                root._endHovered = dEnd < dStart;
                return;
            }
            const curX = mouse.x - trackSlot.x;
            const delta = curX - root._dragStartX;
            root._dragStartX = curX;
            root.state._dragBy(root._activeThumb === 0, delta, root._emitRange);
        }

        onExited: {
            root._startHovered = false;
            root._endHovered = false;
        }

        onPressed: mouse => {
            const trackX = mouse.x - trackSlot.x;
            const isStart = root.state._pickThumb(trackX);
            root._activeThumb = isStart ? 0 : 1;
            root._startVisualFocus = false;
            root._endVisualFocus = false;
            if (isStart) {
                root._startPressed = true;
                startFocus.forceActiveFocus(Qt.MouseFocusReason);
            } else {
                root._endPressed = true;
                endFocus.forceActiveFocus(Qt.MouseFocusReason);
            }
            root._draggingPointer = true;
            root.state._dragging = true;
            root._dragStartX = trackX;
            root.state._pressAt(isStart, trackX, root._emitRange);
        }

        onReleased: {
            if (!root._draggingPointer) return;
            root._draggingPointer = false;
            root._startPressed = false;
            root._endPressed = false;
            root._activeThumb = -1;
            root.state._dragging = false;
            root.valueChangeFinished();
        }

        onCanceled: {
            root._draggingPointer = false;
            root._startPressed = false;
            root._endPressed = false;
            root._activeThumb = -1;
            root.state._dragging = false;
        }
    }

    Component.onCompleted: _syncStateMeta()
}
