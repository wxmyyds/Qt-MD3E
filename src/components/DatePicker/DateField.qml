import QtQuick
import QtQuick.Templates as T
import MD3E.Theme

Item {
    id: root
    required property DateModel calendar
    required property string label
    property string value
    property bool docked: false
    readonly property bool keyboardOpen: trigger.activeFocus && trigger.keyboardActivation
    property bool dirty: false
    property bool failed: false
    readonly property string parsed: dirty || failed ? calendar.parse(field.text) : value
    readonly property bool acceptable: calendar.allowed(parsed)
    readonly property color ink: failed ? Theme.colors.error : field.activeFocus ? calendar.picker.accentColor : Theme.colors.onSurfaceVariant
    signal finished(string result)
    signal submitted()
    implicitHeight: box.height + 24
    function edit(keyboard) { field.forceActiveFocus(keyboard ? Qt.TabFocusReason : Qt.OtherFocusReason); }
    function reset() {
        dirty = false;
        failed = false;
        field.text = calendar.format(value);
    }
    function finish() {
        if (!dirty) return;
        failed = !acceptable && !(docked && !field.text.trim());
        const result = parsed;
        dirty = false;
        if (!failed) {
            field.text = calendar.format(result);
            finished(result);
        }
    }
    onValueChanged: reset()
    Component.onCompleted: reset()
    Connections { target: root.calendar; function onHintChanged() { root.reset(); } }
    Rectangle {
        id: box
        width: parent.width
        height: Appearance.datePicker.fieldHeight
        radius: Appearance.datePicker.fieldRadius
        color: "transparent"
        border.width: field.activeFocus ? 2 : 1
        border.color: field.activeFocus || root.failed ? root.ink : field.hovered ? Theme.colors.onSurface : Theme.colors.outline
        T.TextField {
            id: field
            objectName: root.objectName + "Edit"
            anchors.fill: parent
            leftPadding: root.docked && mirrored ? Appearance.datePicker.cell : 16
            rightPadding: root.docked && !mirrored ? Appearance.datePicker.cell : 12
            horizontalAlignment: TextInput.AlignLeft
            verticalAlignment: TextInput.AlignVCenter
            hoverEnabled: true
            selectByMouse: true
            color: root.calendar.picker.contentColor
            font.family: Typography.bodyLarge.family
            font.pixelSize: Typography.bodyLarge.pixelSize
            selectionColor: Theme.colors.primaryContainer
            selectedTextColor: Theme.colors.onPrimaryContainer
            inputMethodHints: Qt.ImhDate
            Accessible.name: root.label
            Accessible.description: help.text
            onTextEdited: { root.dirty = true; root.failed = false; }
            onEditingFinished: root.finish()
            onAccepted: { root.finish(); if (!root.failed) root.submitted(); }
        }
        Rectangle {
            anchors.left: parent.left; anchors.leftMargin: 12; y: -height / 2
            width: title.width + 8; height: title.height
            color: root.docked ? root.calendar.picker.fieldBackgroundColor : root.calendar.picker.containerColor
            Text {
                id: title
                x: 4
                text: root.label; textFormat: Text.PlainText
                width: Math.min(implicitWidth, box.width - 32); elide: Text.ElideRight
                color: root.ink
                font.family: Typography.bodySmall.family; font.pixelSize: Typography.bodySmall.pixelSize
            }
        }
        IconButton {
            id: trigger
            objectName: "dateOpen"
            // A restored button can receive Space/Return without a new Tab focus event.
            property bool keyboardActivation: false
            Keys.onShortcutOverride: event => {
                keyboardActivation = [Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(event.key);
            }
            onActiveFocusChanged: if (!activeFocus) keyboardActivation = false
            visible: root.docked
            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
            variant: "standard"; iconName: "calendar_today"; text: qsTr("Open calendar")
            onClicked: root.calendar.picker.open()
        }
    }
    Text {
        id: help
        y: box.height + 4; x: 12; width: root.width - 24
        text: (root.failed ? qsTr("Invalid: ") : "") + root.calendar.hint
        font.family: Typography.bodySmall.family; font.pixelSize: Typography.bodySmall.pixelSize
        color: root.failed ? Theme.colors.error : Theme.colors.onSurfaceVariant
    }
}
