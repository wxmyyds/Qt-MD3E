import QtQuick
import QtQuick.Templates as T

T.Control {
    id: host

    required property SliderScale scaleState
    required property real currentValue
    required property real minimum
    required property real maximum
    property bool vertical: false
    property bool reverse: false
    property bool _space: false
    signal adjust(real next)

    focusPolicy: Qt.StrongFocus
    Accessible.role: Accessible.Slider
    Accessible.focusable: enabled
    Accessible.focused: activeFocus
    Accessible.description: String(currentValue)
    Accessible.onIncreaseAction: move(1, false)
    Accessible.onDecreaseAction: move(-1, false)
    onActiveFocusChanged: if (!activeFocus) _space = false

    function takePointerFocus() {
        forceActiveFocus(Qt.MouseFocusReason);
        // Changing input mode on the already focused handle does not move focus.
        focusReason = Qt.MouseFocusReason;
    }

    function move(direction, large) {
        if (!enabled || !scaleState) return;
        const value = currentValue + direction * scaleState._stepDelta(large);
        const next = scaleState._snap(value, minimum, maximum);
        if (next !== currentValue) adjust(next);
    }

    Keys.onPressed: event => {
        if (!enabled || !scaleState) return;
        const key = event.key;
        const page = key === Qt.Key_PageUp || key === Qt.Key_PageDown;
        const large = page || _space || !!(event.modifiers & Qt.ShiftModifier);
        let direction = 0;
        if (key === Qt.Key_Space) {
            _space = true;
        } else if (key === Qt.Key_Home || key === Qt.Key_End) {
            const next = key === Qt.Key_Home ? minimum : maximum;
            if (next !== currentValue) adjust(next);
        } else if (key === Qt.Key_Up || key === Qt.Key_PageUp) {
            direction = vertical && !reverse ? -1 : 1;
        } else if (key === Qt.Key_Down || key === Qt.Key_PageDown) {
            direction = vertical && !reverse ? 1 : -1;
        } else if (!vertical && key === Qt.Key_Right) {
            direction = reverse ? -1 : 1;
        } else if (!vertical && key === Qt.Key_Left) {
            direction = reverse ? 1 : -1;
        } else {
            return;
        }
        event.accepted = true;
        focusReason = Qt.TabFocusReason;
        if (direction) move(direction, large);
    }
    Keys.onReleased: event => {
        if (event.key === Qt.Key_Space) {
            if (!event.isAutoRepeat) _space = false;
            event.accepted = true;
        }
    }
}
