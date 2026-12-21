import QtQuick
import QtQuick.Templates as T
import MD3E.Theme

T.Control {
    id: root
    required property Item panel
    required property bool isHour
    readonly property Item picker: panel.picker
    readonly property QtObject metrics: panel.metrics
    readonly property bool input: panel.mode === "input"
    readonly property bool scroll: panel.mode === "scroll"
    readonly property bool selected: input ? edit.activeFocus : !scroll && panel.hours === isHour
    readonly property int value: isHour ? panel.displayedHour : panel.minute
    readonly property int count: !isHour ? 60 : panel.twelve ? 12 : 24
    readonly property int first: isHour && panel.twelve ? 1 : 0
    readonly property string label: isHour ? qsTr("Hour") : qsTr("Minute")
    readonly property bool invalid: input && (parsed < first || parsed >= first + count)
    readonly property bool failed: invalid && (!edit.activeFocus || edit.text.length === 2 || finished)
    readonly property bool moving: scroll && (drag.dragging || snap.running)
    property int parsed: 0
    function parse(text) {
        let n = 0;
        if (!text.length) return -1;
        for (const ch of text) {
            const d = /[0-9]/.test(ch) ? Number(ch) : ch.charCodeAt(0) - picker.locale.zeroDigit.charCodeAt(0);
            if (d < 0 || d > 9) return -1;
            n = n * 10 + d;
        }
        return n;
    }
    property bool finished: false
    property real position: 0
    signal advance()
    // Keep the current tab stop until focus has transferred to the editor.
    focusPolicy: input && !activeFocus ? Qt.NoFocus : Qt.StrongFocus
    hoverEnabled: true
    font.family: Typography.displayLarge.family; font.pixelSize: Typography.displayLarge.pixelSize; font.weight: Font.Medium
    Accessible.ignored: input
    Accessible.role: scroll ? Accessible.SpinBox : Accessible.Button
    Accessible.name: label + " " + panel.digits(value)
    Accessible.checkable: !scroll; Accessible.checked: selected
    Accessible.onIncreaseAction: if (scroll) step(1)
    Accessible.onDecreaseAction: if (scroll) step(-1)
    Accessible.onPressAction: if (!scroll) panel.activate(isHour, true)
    function wrap(n) { return ((n - first) % count + count) % count + first; }
    function reset() {
        snap.stop(); position = value;
        parsed = value; edit.text = panel.digits(value); finished = false;
    }
    function takeFocus(keyboard) {
        const reason = keyboard ? Qt.TabFocusReason : Qt.OtherFocusReason;
        if (input) { edit.forceActiveFocus(reason); edit.selectAll(); }
        else forceActiveFocus(reason);
    }
    function endEditing() { edit.focus = false; }
    function finish() {
        finished = true;
        if (invalid) return;
        panel.setValue(isHour, parsed);
        edit.text = panel.digits(value);
    }
    function settle(target) {
        snap.stop(); snap.to = target;
        if (position === target) { position = wrap(target); panel.setValue(isHour, position); }
        else snap.start();
    }
    function step(delta) { settle((snap.running ? snap.to : Math.round(position)) + delta); }
    onValueChanged: if (!input || !edit.activeFocus) reset()
    onInputChanged: if (edit) reset()
    Keys.onPressed: event => {
        if (input) return;
        focusReason = Qt.TabFocusReason;
        const k = event.key;
        if (k === Qt.Key_Left || k === Qt.Key_Right) panel.focusField((k === Qt.Key_Left) !== mirrored);
        else if (scroll && (k === Qt.Key_Up || k === Qt.Key_Down)) step(k === Qt.Key_Up ? -1 : 1);
        else if ([Qt.Key_Space, Qt.Key_Enter, Qt.Key_Return].includes(k)) {
            if (scroll) advance(); else panel.activate(isHour, true);
        } else return;
        event.accepted = true;
    }
    background: Rectangle {
        radius: root.metrics.fieldRadius
        color: root.failed ? Theme.colors.errorContainer : root.picker.fieldColor
        border.width: root.failed || root.selected ? root.metrics.outline : 0
        border.color: root.failed ? Theme.colors.error : root.picker.accentColor
        StateLayer {
            anchors.fill: parent; layerRadius: parent.radius
            color: root.picker.contentColor; hovered: root.hovered; focused: root.visualFocus
            visible: !ripple.active
        }
        RippleEffect {
            id: ripple
            anchors.fill: parent; shapeRadius: parent.radius; color: root.picker.contentColor
        }
        Rectangle {
            anchors.fill: parent; anchors.margins: -root.metrics.focusOffset - root.metrics.focusThickness
            radius: parent.radius - anchors.margins; color: "transparent"
            border.width: root.metrics.focusThickness; border.color: root.picker.focusIndicatorColor
            visible: root.visualFocus || (edit.activeFocus && [Qt.TabFocusReason, Qt.BacktabFocusReason, Qt.ShortcutFocusReason].includes(edit.focusReason))
        }
    }
    contentItem: Item {
        clip: true
        Item {
            id: strip
            anchors.fill: parent
            visible: !root.input
            Repeater {
                model: root.scroll ? 5 : 1
                delegate: Text {
                    required property int index
                    readonly property int slot: Math.round(root.position) + index - (root.scroll ? 2 : 0)
                    readonly property real distance: slot - root.position
                    width: strip.width; height: root.metrics.activeHeight
                    y: (strip.height - height) / 2 + distance * height
                    text: root.panel.digits(root.wrap(slot))
                    horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                    font: root.font
                    scale: 1 - Math.min(1, Math.abs(distance)) * 0.18
                    opacity: 1 - Math.min(1, Math.abs(distance)) * 0.45
                    color: root.selected ? root.picker.accentColor : root.picker.contentColor
                    Behavior on color { ColorAnimation { duration: root.metrics.duration } }
                    Accessible.ignored: true
                }
            }
        }
        T.TextField {
            id: edit
            objectName: root.objectName + "Edit"
            anchors.fill: parent
            visible: root.input; enabled: root.input
            maximumLength: 2; selectByMouse: true
            horizontalAlignment: TextInput.AlignHCenter; verticalAlignment: TextInput.AlignVCenter
            inputMethodHints: Qt.ImhDigitsOnly
            font: root.font; color: root.failed ? Theme.colors.onErrorContainer : activeFocus ? root.picker.accentColor : root.picker.contentColor
            selectionColor: root.picker.periodColor; selectedTextColor: root.picker.periodContentColor
            Accessible.name: root.label
            Accessible.description: root.failed ? qsTr("Invalid time") : ""
            onTextEdited: {
                root.finished = false;
                root.parsed = root.parse(text);
                if (!root.invalid) root.panel.setValue(root.isHour, root.parsed);
            }
            onEditingFinished: if (root.input) root.finish()
            onAccepted: { root.finish(); if (!root.invalid) root.advance(); }
        }
        MouseArea {
            id: drag
            anchors.fill: parent; enabled: !root.input
            preventStealing: root.scroll
            property real origin
            property real start
            property bool dragging: false
            property real remainder: 0
            onPressed: mouse => {
                root.forceActiveFocus(Qt.MouseFocusReason); root.focusReason = Qt.MouseFocusReason;
                snap.stop(); origin = root.position; start = mouse.y;
                ripple.startAt(mouse.x, mouse.y);
            }
            onPositionChanged: mouse => {
                if (!pressed || !root.scroll) return;
                if (Math.abs(mouse.y - start) > Qt.styleHints.startDragDistance) dragging = true;
                if (dragging) root.position = origin + (start - mouse.y) / root.metrics.activeHeight;
            }
            onReleased: mouse => {
                ripple.finish();
                if (root.scroll) {
                    const offset = dragging ? 0 : Math.round((mouse.y - height / 2) / root.metrics.activeHeight);
                    dragging = false;
                    root.settle(Math.round(root.position) + offset);
                } else if (containsMouse) root.panel.activate(root.isHour, false);
            }
            onCanceled: { dragging = false; ripple.finish(); root.reset(); }
            onWheel: wheel => {
                if (root.activeFocus) root.focusReason = Qt.MouseFocusReason;
                if (!root.scroll) { wheel.accepted = false; return; }
                remainder -= wheel.pixelDelta.y ? wheel.pixelDelta.y / root.metrics.activeHeight : wheel.angleDelta.y / 120;
                const steps = Math.trunc(remainder);
                if (steps) { root.step(steps); remainder -= steps; }
            }
        }
    }
    TimeMotion {
        id: snap
        target: root; property: "position"
        onFinished: {
            root.position = root.wrap(to);
            root.panel.setValue(root.isHour, root.position);
        }
    }
}
