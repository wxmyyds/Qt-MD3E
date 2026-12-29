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
    readonly property real _outerCorner: trackLoader.item instanceof SliderTrack
        ? trackLoader.item._corner : _spec.trackCorners[_sizeIdx]
    readonly property real _crossSize: Math.max(_spec.minimumTarget, _handleLength, _trackThickness)
    readonly property bool _rtl: LayoutMirroring.enabled

    property int _activeThumb: -1 // 0 = start, 1 = end, -1 = none
    readonly property bool _startPressed: _activeThumb === 0
    readonly property bool _endPressed: _activeThumb === 1
    property bool _startHovered: false
    property bool _endHovered: false
    readonly property bool _startVisualFocus: enabled && startFocus.visualFocus
    readonly property bool _endVisualFocus: enabled && endFocus.visualFocus
    property RangeSliderState _dragState: null
    property bool _overlap: false
    property real _pressX: 0

    SliderGeometry { id: geom }

    implicitWidth: _spec.defaultLength
    implicitHeight: _crossSize
    Layout.minimumWidth: _spec.minimumTarget * 2
    Layout.minimumHeight: _crossSize

    Accessible.ignored: true

    function _syncStateMeta() {
        if (!state) return;
        state._rtl = _rtl;
        state._startVisualFocus = _startVisualFocus;
        state._endVisualFocus = _endVisualFocus;
        state._startThumbWidth = startSlot.width;
        state._endThumbWidth = endSlot.width;
    }

    onStateChanged: {
        _cancelDrag();
        _syncStateMeta();
    }
    Component.onDestruction: _cancelDrag()
    on_RtlChanged: _syncStateMeta()
    on_StartVisualFocusChanged: _syncStateMeta()
    on_EndVisualFocusChanged: _syncStateMeta()
    onEnabledChanged: {
        if (!enabled) {
            _startHovered = false;
            _endHovered = false;
            _cancelDrag();
        }
    }

    function _cancelDrag() {
        if (_dragState) _dragState._dragging = false;
        _dragState = null;
        _activeThumb = -1;
        _overlap = false;
    }

    function _emitRange(start, next) {
        let nextStart = state.startValue;
        let nextEnd = state.endValue;
        if (start) {
            nextStart = Math.min(next, nextEnd);
            if (nextStart === state.startValue) return;
        } else {
            nextEnd = Math.max(next, nextStart);
            if (nextEnd === state.endValue) return;
        }
        if (start) state.startValue = nextStart;
        else state.endValue = nextEnd;
        valueChange(state.startValue, state.endValue);
    }

    function _finishValueChange() {
        valueChangeFinished();
    }

    function _select(start) {
        _activeThumb = start ? 0 : 1;
        (start ? startFocus : endFocus).takePointerFocus();
    }

    function _movePointer(x) {
        const logical = _rtl ? trackSlot.width - x : x;
        _emitRange(_startPressed, geom.valueAt(state, logical, trackSlot.width, _outerCorner));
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
        x: (root._rtl ? endSlot.width : startSlot.width) / 2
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
    SliderFocus {
        id: startFocus
        objectName: "rangeStartThumb"
        x: trackSlot.x + root._startPos - width / 2
        y: (root.height - height) / 2
        width: Math.max(root._spec.minimumTarget, startSlot.width)
        height: root._crossSize
        focus: true
        scaleState: root.state
        currentValue: scaleState ? scaleState.startValue : 0
        minimum: scaleState ? scaleState.trackRange.x : 0
        maximum: scaleState ? scaleState.endValue : 0
        reverse: root._rtl
        Accessible.name: root.Accessible.name ? (root.Accessible.name + " start") : "Range start"
        onAdjust: next => {
            root._emitRange(true, next);
            root._finishValueChange();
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
    SliderFocus {
        id: endFocus
        objectName: "rangeEndThumb"
        x: trackSlot.x + root._endPos - width / 2
        y: (root.height - height) / 2
        width: Math.max(root._spec.minimumTarget, endSlot.width)
        height: root._crossSize
        scaleState: root.state
        currentValue: scaleState ? scaleState.endValue : 0
        minimum: scaleState ? scaleState.startValue : 0
        maximum: scaleState ? scaleState.trackRange.y : 0
        reverse: root._rtl
        Accessible.name: root.Accessible.name ? (root.Accessible.name + " end") : "Range end"
        onAdjust: next => {
            root._emitRange(false, next);
            root._finishValueChange();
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
        property int thumbIndex: 0
        shown: root._indicatorThumb >= 0
        Connections {
            target: root
            function on_IndicatorThumbChanged() {
                if (root._indicatorThumb >= 0) valueBubble.thumbIndex = root._indicatorThumb;
            }
        }
        text: {
            if (!root.state) return "";
            const val = thumbIndex === 0 ? root.state.startValue : root.state.endValue;
            if (typeof root.valueFormatter === "function") return String(root.valueFormatter(val));
            return geom.formatValue(val, root.state.steps);
        }
        readonly property Item targetSlot: thumbIndex === 0 ? startSlot : endSlot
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
            const x = mouse.x - trackSlot.x;
            if (!root._dragState) {
                root._startHovered = Math.abs(x - root._startPos) <= Math.abs(x - root._endPos);
                root._endHovered = !root._startHovered;
                return;
            }
            if (root._overlap) {
                if (Math.abs(x - root._pressX) < 1) return;
                root._overlap = false;
                root._select(root._rtl ? x > root._pressX : x < root._pressX);
            }
            root._movePointer(x);
        }

        onExited: {
            root._startHovered = false;
            root._endHovered = false;
        }

        onPressed: mouse => {
            if (!root.state) return;
            const x = mouse.x - trackSlot.x;
            root._pressX = x;
            root._dragState = root.state;
            const coincident = root._startPos === root._endPos;
            root._overlap = coincident && Math.abs(x - root._startPos) <= startSlot.width / 2;
            root._select(coincident ? (root._rtl ? x > root._startPos : x < root._startPos)
                                    : Math.abs(x - root._startPos) <= Math.abs(x - root._endPos));
            if (!root._dragState) return;
            root._dragState._dragging = true;
            if (!root._overlap) root._movePointer(x);
        }
        onReleased: {
            if (!root._dragState) return;
            root._cancelDrag();
            root._finishValueChange();
        }
        onCanceled: root._cancelDrag()
    }

    Component.onCompleted: _syncStateMeta()
}
