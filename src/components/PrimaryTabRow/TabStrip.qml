pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Theme

Item {
    id: root
    required property int selectedTabIndex
    default property alias tabs: host.data
    property color containerColor: _primary ? TabRowDefaults.primaryContainerColor : TabRowDefaults.secondaryContainerColor
    property color contentColor: _primary ? TabRowDefaults.primaryContentColor : TabRowDefaults.secondaryContentColor
    property Component indicator: _primary ? TabRowDefaults.primaryIndicator : TabRowDefaults.secondaryIndicator
    property Component divider: Component { Divider { color: Appearance.tabs.dividerColor } }

    required property bool _primary
    property QtObject _state
    property real _edge: 0
    property real _minimum: 0
    readonly property bool _rtl: LayoutMirroring.enabled
    readonly property QtObject _spec: Appearance.tabs
    readonly property var _items: Array.from(host.children).filter(item => item instanceof TabButton)
    readonly property real _range: Math.max(0, viewport.contentWidth - width)
    readonly property bool _moving: viewport.moving || scroll.running
    readonly property real _naturalWidth: _items.reduce((sum, item) => sum + Math.max(item.implicitWidth, _minimum), 2 * _edge)
    readonly property var _positions: {
        let start = _edge;
        return _items.map(item => {
            const w = _state ? Math.max(_minimum, item.implicitWidth) : width / _items.length;
            const left = _rtl ? viewport.contentWidth - start - w : start;
            start += w;
            return {left, right: left + w, width: w, contentWidth: item._measure(w)};
        });
    }
    implicitWidth: _state ? _naturalWidth : _items.length * _items.reduce((w, item) => Math.max(w, item.implicitWidth), 0)
    implicitHeight: _items.reduce((h, item) => Math.max(h, item.implicitHeight), _spec.height)
    LayoutMirroring.childrenInherit: true
    Accessible.role: Accessible.PageTabList
    clip: true

    function _navigate(item, key) {
        const targets = _items.filter(tab => tab.visible && tab.enabled);
        const forward = key === Qt.Key_End || key === (_rtl ? Qt.Key_Left : Qt.Key_Right);
        const i = key === Qt.Key_Home ? 0 : key === Qt.Key_End ? targets.length - 1
            : targets.indexOf(item) + (forward ? 1 : -1);
        if (targets[i]) targets[i]._focus(forward ? Qt.TabFocusReason : Qt.BacktabFocusReason);
    }
    function _reveal(index, center) {
        const p = _positions[index];
        if (!_state) return;
        viewport.cancelFlick();
        scroll.stop();
        if (!p || width <= 0) return;
        if (!center && p.left >= viewport.contentX && p.right <= viewport.contentX + width) return;
        const x = center || p.width >= width ? p.left + (p.width - width) / 2
            : p.left < viewport.contentX ? p.left : p.right - width;
        const target = Math.max(0, Math.min(_range, x));
        if (visible && enabled && _ready && viewport.contentX !== target) {
            scroll.from = viewport.contentX;
            scroll.to = target;
            scroll.start();
        } else viewport.contentX = target;
    }
    function _restore() {
        if (!_state || !_ready) return;
        _pendingRestore = !_items.length || width <= 0;
        if (_pendingRestore) return;
        viewport.cancelFlick();
        scroll.stop();
        const logical = Math.max(0, Math.min(_range, _state.value));
        viewport.contentX = _rtl ? _range - logical : logical;
        if (_state.value !== logical) _state.value = logical;
    }
    function _layout() {
        if (!_ready || !_state) return;
        if (_pendingRestore) {
            _restore();
            return;
        }
        // Resizing changes the logical RTL offset even when contentX stays zero.
        viewport.publish();
        const focused = _items.findIndex(tab => tab._keyboardFocus);
        if (focused >= 0 && focused !== selectedTabIndex) _reveal(focused, false);
        else _reveal(selectedTabIndex, true);
    }
    property bool _pendingRestore: false
    property bool _ready: false
    Component.onCompleted: {
        if (_state && !_state.value) _reveal(selectedTabIndex, true);
        _ready = true;
        if (_state?.value) _restore();
        else viewport.publish();
    }
    on_StateChanged: _restore()
    on_PositionsChanged: if (_ready) Qt.callLater(_layout)
    onWidthChanged: if (_ready) Qt.callLater(_layout)
    onSelectedTabIndexChanged: if (_ready) _reveal(selectedTabIndex, true)
    Connections {
        target: root._state
        function onValueChanged() {
            if (!viewport.publishing) root._restore();
        }
    }
    Rectangle { anchors.fill: parent; color: root.containerColor }
    Loader {
        objectName: "tabDivider"
        anchors.bottom: parent.bottom
        width: parent.width
        sourceComponent: root.divider
    }
    Flickable {
        id: viewport
        objectName: "tabViewport"
        anchors.fill: parent
        contentWidth: root._state ? Math.max(width, root._naturalWidth) : width
        contentHeight: height
        interactive: !!root._state && root._range > 0
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.HorizontalFlick
        onMovementStarted: scroll.stop()
        property bool publishing: false
        onContentXChanged: publish()
        function publish() {
            if (!root._state || !root._ready || root._pendingRestore) return;
            publishing = true;
            const x = Math.max(0, Math.min(root._range, contentX));
            root._state.value = root._rtl ? root._range - x : x;
            publishing = false;
        }
        Item {
            id: host
            readonly property Item tabStrip: root
            width: viewport.contentWidth
            height: viewport.height
        }
        Loader {
            id: mark
            objectName: "tabIndicator"
            sourceComponent: root.indicator
            readonly property var tabPositions: root._positions
            readonly property int selectedTabIndex: root.selectedTabIndex
            readonly property var position: tabPositions[selectedTabIndex]
            visible: !!position && width > 0
            readonly property real targetWidth: !position ? 0 : !root._primary ? position.width
                : Math.min(position.width, Math.max(root._spec.minIndicatorWidth, position.contentWidth - 2 * root._spec.indicatorInset))
            width: targetWidth
            x: position ? position.left + (position.width - targetWidth) / 2 : 0
            y: viewport.height - height
            Accessible.ignored: true
            Behavior on x { enabled: root._ready && root.visible && !!mark.position; Spatial {} }
            Behavior on width { enabled: root._ready && root.visible && !!mark.position; Spatial {} }
        }
    }
    component Spatial: NumberAnimation {
        duration: root._spec.spatialMotion.duration
        easing.type: Easing.BezierSpline
        easing.bezierCurve: root._spec.spatialMotion.curve
    }
    Spatial {
        id: scroll
        property real offset: 0
        target: scroll
        property: "offset"
        onOffsetChanged: viewport.contentX = Math.max(0, Math.min(root._range, offset))
    }
}
