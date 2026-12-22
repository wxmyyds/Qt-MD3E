import QtQuick
import MD3E.Theme

QtObject {
    id: root
    enum SheetValue { Hidden, PartiallyExpanded, Expanded }
    property int initialValue: SheetState.Hidden
    property var enabledValues: [SheetState.Hidden, SheetState.PartiallyExpanded, SheetState.Expanded]
    property var confirmValueChange: value => true
    readonly property int currentValue: _current
    readonly property int targetValue: _target
    readonly property bool isVisible: currentValue !== SheetState.Hidden
    readonly property bool isAnimationRunning: _motion.running
    readonly property bool hasExpandedState: _maximum > 0
    readonly property bool hasPartiallyExpandedState: hasExpandedState && _allowsPartial
    function requireOffset() {
        if (!_host || !_host.span) throw new Error("SheetState has not been laid out");
        return _host.span - _extent;
    }
    function show() { _request(_allowsPartial ? SheetState.PartiallyExpanded : SheetState.Expanded, false, true); }
    function expand() { _request(SheetState.Expanded, false); }
    function partialExpand() { _request(SheetState.PartiallyExpanded, false); }
    function hide() { _request(SheetState.Hidden, false); }

    property Item _host
    property int _current: SheetState.Hidden
    property int _target: SheetState.Hidden
    property bool _ready: false
    property bool _dragging: false
    property int _dragOrigin: SheetState.Hidden
    property bool _dismiss: false
    property real _position: 0
    readonly property real _maximum: _host ? _host.maximum : 0
    readonly property bool _horizontal: !!_host && _host.horizontal
    readonly property bool _allowsPartial: !_horizontal && enabledValues.includes(SheetState.PartiallyExpanded)
    readonly property real _partial: _host && _allowsPartial ? Math.min(_maximum, _host.span / 2) : 0
    readonly property bool _distinct: hasPartiallyExpandedState && _partial < _maximum
    readonly property real _minimum: enabledValues.includes(SheetState.Hidden) ? 0 : hasPartiallyExpandedState ? _partial : _maximum
    readonly property real _extent: Math.min(_maximum, Math.max(0, _position))
    // An external state may already have a bottom-only target when attached.
    readonly property bool _present: !(_horizontal && _target === SheetState.PartiallyExpanded)
        && (_target !== SheetState.Hidden || isVisible || _dragging || _position > 0)
    readonly property QtObject _spec: _horizontal ? Appearance.sideSheet : Appearance.bottomSheet
    signal _dismissed()
    function _anchor(value) {
        return value === SheetState.Expanded ? _maximum : value === SheetState.PartiallyExpanded ? _partial : 0;
    }
    function _finish() {
        const notify = _dismiss && _target === SheetState.Hidden;
        _dismiss = false;
        _position = _anchor(_target);
        _current = _target;
        if (notify) _dismissed();
    }
    function _move(value, user, spatial) {
        _motion.stop();
        _target = value;
        _dragging = false;
        _dismiss = user && value === SheetState.Hidden;
        const end = _anchor(value);
        if (_position === end || !hasExpandedState) { _finish(); return; }
        const spec = spatial ? _spec.showMotion : _spec.hideMotion;
        _motion.to = end;
        _motion.duration = spec.duration;
        _motion.easing.type = spec.type;
        _motion.easing.bezierCurve = spec.bezierCurve;
        _motion.start();
    }
    function _request(value, user, spatial = value === SheetState.Expanded) {
        if (!_ready) _initialize();
        if (!enabledValues.includes(value) || (value === SheetState.PartiallyExpanded && !_allowsPartial)) {
            if (!user) throw new Error("SheetValue is not enabled");
            return;
        }
        if (!_dragging && value === _target) return;
        if ((!_dragging || value !== _dragOrigin) && !confirmValueChange(value)) {
            _cancelDrag();
            return;
        }
        _move(value, user, _dragging || spatial);
    }
    function _back() {
        _request(_distinct && _target === SheetState.Expanded ? SheetState.PartiallyExpanded : SheetState.Hidden, true);
    }
    function _toggle() {
        if (_distinct && _target === SheetState.PartiallyExpanded) expand();
        else if (enabledValues.includes(SheetState.Hidden)) _request(SheetState.Hidden, true);
        else if (_distinct) partialExpand();
    }
    function _begin() {
        // During entry, Hidden is still current, but the approved open anchor is the return point.
        _dragOrigin = _current === SheetState.Hidden ? _target : _current;
        _motion.stop();
        _dismiss = false;
        _dragging = true;
        _position = _extent;
    }
    function _candidate(velocity) {
        const anchors = [];
        if (enabledValues.includes(SheetState.Hidden)) anchors.push(SheetState.Hidden);
        if (_distinct) anchors.push(SheetState.PartiallyExpanded);
        anchors.push(SheetState.Expanded);
        for (let i = 1; i < anchors.length; ++i) {
            const low = _anchor(anchors[i-1]), high = _anchor(anchors[i]);
            if (_extent > high) continue;
            if (_extent === low) return anchors[i-1];
            if (_extent === high) return anchors[i];
            if (Math.abs(velocity) >= _spec.velocityThreshold) return velocity > 0 ? anchors[i] : anchors[i-1];
            const threshold = Math.min(_spec.positionalThreshold, (high - low) / 2);
            const pivot = _anchor(_dragOrigin) <= low ? low + threshold : high - threshold;
            return _extent >= pivot ? anchors[i] : anchors[i-1];
        }
        return SheetState.Expanded;
    }
    function _drag(extent) {
        if (!_dragging) return;
        _position = Math.max(_minimum, Math.min(_maximum, extent));
        _target = _candidate(0);
    }
    function _cancelDrag() {
        if (_dragging) _move(_dragOrigin, false, true);
    }
    function _settle(velocity) {
        if (_dragging) _request(_candidate(velocity), true);
    }
    function _measure() {
        if (!_ready || !_host || _dragging) return;
        if (!enabledValues.includes(_target)) {
            _move(SheetState.Expanded, false, true);
        } else if (_motion.running) {
            if (_motion.to !== _anchor(_target)) _move(_target, _dismiss, _target !== SheetState.Hidden);
        } else _position = _anchor(_current);
    }
    on_HostChanged: {
        if (!_host) _cancelDrag();
        else if (_host.horizontal && _target === SheetState.PartiallyExpanded)
            throw new Error("Side sheets do not support PartiallyExpanded");
    }
    on_MaximumChanged: _measure()
    on_PartialChanged: _measure()
    onEnabledValuesChanged: _measure()
    readonly property NumberAnimation _motion: NumberAnimation {
        target: root; property: "_position"
        onFinished: root._finish()
    }
    // A host may call show() in its own Component.onCompleted before this object completes.
    Component.onCompleted: if (!_ready) _initialize()
    function _initialize() {
        if (_horizontal && initialValue === SheetState.PartiallyExpanded)
            throw new Error("Side sheets do not support PartiallyExpanded");
        if (!enabledValues.includes(SheetState.Expanded) || !enabledValues.includes(initialValue))
            throw new Error("enabledValues must include Expanded and initialValue");
        _target = initialValue;
        _finish();
        _ready = true;
    }
}
