import QtQuick
import MD3E.Theme

Item {
    id: host

    required property SnackbarHostState hostState
    property Component snackbar: Component { Snackbar {} }
    readonly property QtObject _spec: Appearance.snackbar
    readonly property SnackbarData _current: hostState ? hostState.currentSnackbarData : null
    property SnackbarData _presented: null
    property Item _item: null
    property Item _opener: null
    property bool _closing: false
    property bool _ready: false

    implicitWidth: _spec.maximumWidth + 2 * _spec.margin
    implicitHeight: _item ? _item.height + 2 * _spec.margin : 0
    LayoutMirroring.childrenInherit: true

    function _contains(item) {
        while (item && item !== host) item = item.parent;
        return !!item;
    }

    function _rememberFocus() {
        const item = Window.window?.activeFocusItem;
        if (item && !_contains(item)) _opener = item;
    }

    function _refresh() {
        if (!_ready || _closing) return;
        if (_item) {
            if (_presented === _current && visible) return;
            timeout.stop();
            _closing = true;
            const focused = Window.window?.activeFocusItem;
            if (_contains(focused) && _opener?.enabled && _opener.visible)
                _opener.forceActiveFocus(focused.visualFocus ? Qt.TabFocusReason : Qt.OtherFocusReason);
            _item.enabled = false;
            transition.to = 0;
            transition.restart();
            return;
        }
        // A delegate may finish its request in Component.onCompleted. Never construct
        // its successor inside createObject() or a currentSnackbarData notification.
        if (_current && visible) Qt.callLater(_present);
    }

    function _present() {
        if (_item || _closing || !_current || !visible || !snackbar) return;
        _rememberFocus();
        _presented = _current;
        const item = snackbar.createObject(frame, {
            snackbarData: _presented, width: Qt.binding(() => frame.width)
        });
        if (!item) throw new Error("SnackbarHost.snackbar must accept snackbarData");
        if (_presented !== _current || !visible) {
            item.visible = false;
            item.destroy();
            _presented = null;
            return;
        }
        _item = item;
        frame.Accessible.announce(_presented.visuals.message, Accessible.Polite);
        const duration = _presented.visuals.duration;
        if (duration !== SnackbarDuration.Indefinite) {
            timeout.interval = duration === SnackbarDuration.Long ? 10000 : 4000;
            timeout.restart();
        }
        transition.to = 1;
        transition.restart();
    }

    on_CurrentChanged: _refresh()
    onVisibleChanged: _refresh()
    Component.onCompleted: {
        _ready = true;
        _refresh();
    }
    Connections {
        target: host.Window.window
        enabled: !!host._item && !host._closing
        function onActiveFocusItemChanged() { host._rememberFocus(); }
    }
    Keys.onEscapePressed: event => {
        if (_presented && !_closing) _presented.dismiss();
        else event.accepted = false;
    }
    Timer {
        id: timeout
        objectName: "snackbarTimeout"
        onTriggered: if (host._presented && host._presented === host._current) host._presented.dismiss()
    }
    Item {
        id: frame
        objectName: "snackbarFrame"
        width: Math.max(0, Math.min(host._spec.maximumWidth, host.width - 2 * host._spec.margin))
        height: host._item ? host._item.height : 0
        x: (host.width - width) / 2
        y: host.height - height - host._spec.margin
        opacity: 0
        scale: host._spec.hiddenScale
        Accessible.role: Accessible.StatusBar
        Accessible.ignored: !host._item || host._closing
        MouseArea { anchors.fill: parent; z: 1; enabled: host._closing }
    }
    ParallelAnimation {
        id: transition
        property real to: 1
        NumberAnimation {
            target: frame
            property: "opacity"
            to: transition.to
            duration: host._spec.fade.duration
            easing.type: host._spec.fade.type
            easing.bezierCurve: host._spec.fade.bezierCurve
        }
        NumberAnimation {
            target: frame
            property: "scale"
            to: transition.to ? 1 : host._spec.hiddenScale
            duration: host._spec.scale.duration
            easing.type: host._spec.scale.type
            easing.bezierCurve: host._spec.scale.bezierCurve
        }
        onFinished: {
            if (!host._closing) return;
            host._item.destroy();
            host._item = null;
            host._presented = null;
            host._closing = false;
            Qt.callLater(host._refresh);
        }
    }
}
