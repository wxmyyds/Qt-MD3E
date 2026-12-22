import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property color backdrop
    readonly property QtObject metrics: Appearance.scrollField
    readonly property var units: ["seconds", "minutes", "hours", "days", "weeks", "years"]
    readonly property real wheelHeight: settings.compact ? metrics.minimumHeight : metrics.containerHeight
    readonly property int draftValue: parseValue(valueEdit.text)
    readonly property int draftUnit: units.indexOf(unitEdit.text.toLowerCase())
    property bool editing: false
    spacing: 16
    LayoutMirroring.enabled: settings.rtl
    LayoutMirroring.childrenInherit: true

    M.ScrollFieldState { id: valueState; itemCount: 60; index: 7 }
    M.ScrollFieldState { id: unitState; itemCount: example.units.length; index: 1 }

    function digits(value) {
        const locale = Qt.locale();
        return value.toLocaleString(locale, 'f', 0).padStart(2, locale.zeroDigit);
    }
    function parseValue(text) {
        if (text.length < 1 || text.length > 2) return -1;
        const zero = Qt.locale().zeroDigit.charCodeAt(0);
        let value = 0;
        for (const ch of text) {
            const digit = /[0-9]/.test(ch) ? Number(ch) : ch.charCodeAt(0) - zero;
            if (digit < 0 || digit > 9) return -1;
            value = value * 10 + digit;
        }
        return value < valueState.itemCount ? value : -1;
    }
    function startEditing(editor) {
        for (const state of [valueState, unitState]) {
            if (state.isScrollInProgress) state.scrollToOption(state.targetOption);
        }
        valueEdit.text = digits(valueState.selectedOption);
        unitEdit.text = units[unitState.selectedOption];
        editing = true;
        editor.forceActiveFocus(Qt.TabFocusReason);
        editor.selectAll();
    }
    function handleWheelKey(event, editor) {
        if (![Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter].includes(event.key)) return;
        event.accepted = true;
        if (!event.isAutoRepeat) startEditing(editor);
    }
    function finishEditing(commit) {
        if (commit) {
            if (draftValue < 0 || draftUnit < 0) {
                const invalid = draftValue < 0 ? valueEdit : unitEdit;
                invalid.forceActiveFocus(Qt.TabFocusReason);
                invalid.selectAll();
                return;
            }
            valueState.scrollToOption(draftValue);
            unitState.scrollToOption(draftUnit);
        }
        const wheel = unitEdit.activeFocus ? unitWheel : valueWheel;
        editing = false;
        wheel.forceActiveFocus(Qt.OtherFocusReason);
    }

    component Label: Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        horizontalAlignment: Text.AlignLeft
        font.family: Typography.bodyMedium.family
        font.pixelSize: Typography.bodyMedium.pixelSize
        color: Theme.colors.onSurfaceVariant
    }
    component Editor: T.TextField {
        id: editor
        required property string errorText
        visible: example.editing
        opacity: enabled ? 1 : example.metrics.disabledOpacity
        Layout.fillWidth: true
        Layout.preferredHeight: example.metrics.itemHeight
        horizontalAlignment: TextInput.AlignHCenter
        verticalAlignment: TextInput.AlignVCenter
        selectByMouse: true
        clip: true
        padding: 8
        font.family: Typography.headlineMedium.family
        font.pixelSize: Typography.headlineMedium.pixelSize
        color: Theme.colors.primary
        selectionColor: Theme.colors.primaryContainer
        selectedTextColor: Theme.colors.onPrimaryContainer
        cursorDelegate: Rectangle { width: 2; color: Theme.colors.primary }
        background: Rectangle {
            color: Theme.colors.surfaceContainerLowest
            radius: example.metrics.radius
            border.width: example.metrics.outlineWidth
            border.color: Theme.colors.primary
        }
        Accessible.description: errorText
        onAccepted: example.finishEditing(true)
        Keys.onEscapePressed: example.finishEditing(false)
    }

    Label {
        text: example.editing ? "输入 0–59 的整数。单位支持前缀补全，例如输入 mi 补全为 minutes。按回车提交，Esc 取消。"
            : "滚动选择数值和单位，可循环滚动。聚焦滚轮后按空格或回车切换到手动输入。"
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: fields.implicitHeight + 32
        color: example.backdrop
        radius: 24
        enabled: example.settings.enabled
        GridLayout {
            id: fields
            anchors.centerIn: parent
            columns: parent.width >= example.metrics.minWidths[0] + example.metrics.minWidths[2] + columnSpacing + 32 ? 2 : 1
            columnSpacing: 16
            rowSpacing: 16
            ColumnLayout {
                Layout.alignment: Qt.AlignHCenter | Qt.AlignTop
                Layout.preferredWidth: example.metrics.minWidths[0]
                spacing: 8
                Label { text: valueWheel.contentDescription; horizontalAlignment: Text.AlignHCenter }
                M.ScrollField {
                    id: valueWheel
                    objectName: "scrollValue"
                    state: valueState
                    contentDescription: "数值"
                    visible: !example.editing
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredHeight: example.wheelHeight
                    Keys.onPressed: event => example.handleWheelKey(event, valueEdit)
                }
                Editor {
                    id: valueEdit
                    objectName: "scrollValueEdit"
                    Accessible.name: valueWheel.contentDescription
                    inputMethodHints: Qt.ImhDigitsOnly
                    errorText: example.draftValue < 0 ? "请输入 0–59 的整数" : ""
                }
                Label {
                    objectName: "scrollValueError"
                    visible: example.editing && text.length > 0
                    color: Theme.colors.error
                    text: valueEdit.errorText
                }
            }
            ColumnLayout {
                Layout.alignment: Qt.AlignHCenter | Qt.AlignTop
                Layout.preferredWidth: example.metrics.minWidths[2]
                spacing: 8
                Label { text: unitWheel.contentDescription; horizontalAlignment: Text.AlignHCenter }
                Item {
                    visible: !example.editing
                    implicitWidth: example.metrics.minWidths[2]
                    implicitHeight: example.wheelHeight
                    M.ScrollField {
                        id: unitWheel
                        objectName: "scrollUnit"
                        state: unitState
                        contentDescription: "单位"
                        width: parent.width
                        height: parent.height
                        fieldAccessibilityDescription: index => example.units[index]
                        field: Text {
                            required property int index
                            required property bool selected
                            text: example.units[index]
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            font.family: Typography.headlineMedium.family
                            font.pixelSize: Typography.headlineMedium.pixelSize
                            color: enabled ? (selected ? unitWheel.colors.selectedContentColor : unitWheel.colors.contentColor)
                                : selected ? unitWheel.colors.disabledSelectedContentColor : unitWheel.colors.disabledContentColor
                        }
                        Keys.onPressed: event => example.handleWheelKey(event, unitEdit)
                    }
                }
                Editor {
                    id: unitEdit
                    objectName: "scrollUnitEdit"
                    Accessible.name: unitWheel.contentDescription
                    inputMethodHints: Qt.ImhNoPredictiveText
                    errorText: example.draftUnit < 0 ? "可选单位：" + example.units.join("、") : ""
                    property bool deleting: false
                    Keys.onPressed: event => deleting = event.key === Qt.Key_Backspace || event.key === Qt.Key_Delete
                    Keys.onReleased: deleting = false
                    onTextEdited: {
                        if (deleting || !text.length || cursorPosition !== length || inputMethodComposing) return;
                        const prefix = text.toLowerCase();
                        const match = example.units.find(unit => unit.startsWith(prefix));
                        if (match && match.length > prefix.length) {
                            text = match;
                            select(prefix.length, match.length);
                        }
                    }
                }
                Label {
                    objectName: "scrollUnitError"
                    Layout.maximumWidth: example.metrics.minWidths[2]
                    visible: example.editing && text.length > 0
                    color: Theme.colors.error
                    text: unitEdit.errorText
                }
            }
        }
    }
    RowLayout {
        enabled: example.settings.enabled
        spacing: 8
        M.Button {
            objectName: "scrollField-switch"
            text: example.editing ? "确认并返回滚轮" : "手动输入"
            onClicked: example.editing ? example.finishEditing(true) : example.startEditing(valueEdit)
        }
        M.Button {
            objectName: "scrollField-cancel"
            visible: example.editing
            text: "取消"
            variant: "text"
            onClicked: example.finishEditing(false)
        }
    }
    Label {
        objectName: "scrollFieldResult"
        color: Theme.colors.onSurface
        text: "已选择：" + example.digits(valueState.selectedOption) + " " + example.units[unitState.selectedOption]
    }
}
