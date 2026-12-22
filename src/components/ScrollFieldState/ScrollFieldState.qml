import QtQuick
import MD3E.Theme

QtObject {
    id: root

    required property int itemCount
    property int index: 0
    property int selectedOption: 0
    readonly property int targetOption: _wrap(_snap.running ? _snap.to : Math.round(_position))
    readonly property bool isScrollInProgress: _dragging || _snap.running

    // Keep an unwrapped position so crossing zero travels exactly one slot.
    property real _position: 0
    property bool _dragging: false
    property bool _ready: false
    property bool _updating: false
    signal _settled(int option)

    function _wrap(page) {
        return itemCount > 0 ? (page % itemCount + itemCount) % itemCount : -1;
    }
    function _clamp(option) {
        return Math.min(itemCount - 1, Math.max(0, Math.round(option)));
    }
    function _sync() {
        _updating = true;
        selectedOption = _wrap(Math.round(_position));
        _updating = false;
    }
    function scrollToOption(option) {
        _snap.stop();
        _dragging = false;
        _position = _clamp(option);
        _sync();
    }
    function animateScrollToOption(option) {
        if (itemCount > 0) _settle(Math.round(_position) + _clamp(option) - selectedOption);
    }
    function _step(delta) {
        if (itemCount > 1) _settle((_snap.running ? _snap.to : Math.round(_position)) + delta);
    }
    function _settle(page) {
        _snap.stop();
        _snap.to = page;
        if (_position === page) _finish();
        else _snap.start();
        _dragging = false;
    }
    function _finish() {
        _dragging = false;
        _settled(selectedOption);
    }
    on_PositionChanged: if (_ready) _sync()
    onSelectedOptionChanged: if (_ready && !_updating) scrollToOption(selectedOption)
    onItemCountChanged: if (_ready) scrollToOption(selectedOption)
    Component.onCompleted: {
        _ready = true;
        scrollToOption(index);
    }
    readonly property NumberAnimation _snap: NumberAnimation {
        target: root; property: "_position"
        duration: Appearance.scrollField.snapMotion.duration
        easing.type: Appearance.scrollField.snapMotion.type
        easing.bezierCurve: Appearance.scrollField.snapMotion.bezierCurve
        onFinished: root._finish()
    }
}
