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
    readonly property bool moving: scroll && wheelState.isScrollInProgress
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
    readonly property real position: wheelState._position + first
    ScrollFieldState {
        id: wheelState
        itemCount: root.count
        index: root.value - root.first
        on_Settled: option => root.panel.setValue(root.isHour, option + root.first)
    }
    signal advance()
    // Keep the current tab stop until focus has transferred to the editor.
    focusPolicy: input && !activeFocus ? Qt.NoFocus : Qt.StrongFocus
    hoverEnabled: true
    font.family: Typography.displayLarge.family; font.pixelSize: Typography.displayLarge.pixelSize; font.weight: Font.Medium
    Accessible.ignored: input
    Accessible.role: scroll ? Accessible.SpinBox : Accessible.Button
    Accessible.name: label + " " + panel.digits(value)
    Accessible.checkable: !scroll; Accessible.checked: selected
    Accessible.onIncreaseAction: if (enabled && scroll) step(1)
    Accessible.onDecreaseAction: if (enabled && scroll) step(-1)
    Accessible.onPressAction: if (!scroll) panel.activate(isHour, true)
    function reset() {
        wheelState.scrollToOption(value - first);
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
    function step(delta) { wheelState._step(delta); }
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
            visible: !pressRipple.active
        }
        RippleEffect {
            id: pressRipple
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
        ScrollWheel {
            anchors.fill: parent
            visible: root.scroll
            host: root
            model: wheelState
            itemHeight: root.metrics.activeHeight
            ripple: pressRipple
            field: Text {
                required property int index
                required property bool selected
                readonly property real distance: Math.min(1, Math.abs(parent.y + parent.height / 2 - root.height / 2) / parent.height)
                text: root.panel.digits(index + root.first)
                font: root.font
                scale: 1 - distance * 0.18
                opacity: 1 - distance * 0.45
                color: root.picker.contentColor
            }
        }
        Text {
            anchors.centerIn: parent
            visible: !root.scroll && !root.input
            text: root.panel.digits(root.value)
            font: root.font
            color: root.selected ? root.picker.accentColor : root.picker.contentColor
            Behavior on color { ColorAnimation { duration: root.metrics.duration } }
            Accessible.ignored: true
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
            anchors.fill: parent
            enabled: !root.input && !root.scroll
            onPressed: mouse => {
                root.forceActiveFocus(Qt.MouseFocusReason);
                root.focusReason = Qt.MouseFocusReason;
                pressRipple.startAt(mouse.x, mouse.y);
            }
            onReleased: pressRipple.finish()
            onCanceled: pressRipple.finish()
            onClicked: root.panel.activate(root.isHour, false)
        }
    }
}
