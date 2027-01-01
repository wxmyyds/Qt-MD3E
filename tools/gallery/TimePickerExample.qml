pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Icons
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property color backdrop
    readonly property bool dial: settings.variant === "dial"
    readonly property bool modal: dial || settings.modal
    readonly property var locale: Qt.locale(settings.english ? "en_US" : "zh_CN")
    readonly property bool use24Hour: settings.hourCycle === "auto"
        ? !locale.timeFormat(Locale.ShortFormat).toLowerCase().includes("ap") : settings.hourCycle === "h24"
    readonly property var dialog: dial ? dialDialog : pickerDialog
    readonly property Component view: settings.variant === "input" ? inputView : scrollView
    spacing: 16

    component Label: Text {
        color: Theme.colors.onSurface
        font.family: Typography.bodyLarge.family
        font.pixelSize: Typography.bodyLarge.pixelSize
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }
    M.TimePickerState {
        id: current
        objectName: "currentTimePicker"
        initialHour: 19
        initialMinute: 5
    }
    M.TimePickerState {
        id: draft
        is24hour: example.use24Hour
    }
    function open() {
        draft.hour = current.hour;
        draft.minute = current.minute;
        draft.hourInput = current.hour;
        draft.minuteInput = current.minute;
        draft.selection = M.TimePickerSelectionMode.Hour;
        dialDialog.inputMode = false;
        dialog.visibleInOverlay = true;
    }

    Label {
        color: Theme.colors.onSurfaceVariant
        text: example.modal ? "打开对话框修改时间。确定后提交，取消则保留原时间。"
            : example.settings.variant === "scroll" ? "滚动选择小时和分钟，选择后立即提交。"
            : "直接输入小时和分钟，有效时间立即提交。"
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: example.modal ? 144 : inlineView.implicitHeight + 32
        radius: 24
        color: example.backdrop
        Loader {
            id: inlineView
            anchors.centerIn: parent
            active: example.visible && !example.modal
            // Recreate the wheel on a cycle change: its option count and index form one selection.
            function configure() {
                sourceComponent = null;
                current.is24hour = example.use24Hour;
                sourceComponent = example.view;
            }
            Component.onCompleted: configure()
            Connections {
                target: example
                function onUse24HourChanged() { inlineView.configure(); }
                function onViewChanged() { inlineView.configure(); }
            }
        }
        M.FilledTonalButton {
            objectName: "openTimePicker"
            anchors.centerIn: parent
            visible: example.modal
            enabled: example.settings.enabled
            onClick: () => example.open()
            MaterialSymbol { text: example.settings.variant === "input" ? "edit" : "schedule" }
            Text { text: example.settings.variant === "input" ? "输入时间" : "选择时间" }
        }
    }
    Component {
        id: scrollView
        M.TimeScroll {
            objectName: "timeScrollView"
            enabled: example.settings.enabled
            state: example.modal ? draft : current
            LayoutMirroring.enabled: example.settings.rtl
        }
    }
    Component {
        id: inputView
        M.TimeInput {
            objectName: "timeInputView"
            enabled: example.settings.enabled
            state: example.modal ? draft : current
            LayoutMirroring.enabled: example.settings.rtl
        }
    }
    Component {
        id: dialView
        M.TimePicker {
            objectName: "timeDial"
            state: draft
            LayoutMirroring.enabled: example.settings.rtl
        }
    }
    Component {
        id: confirm
        M.TextButton {
            objectName: "timeConfirm"
            enabled: draft.isInputValid
            onClick: () => {
                current.hour = draft.hour;
                current.minute = draft.minute;
                example.dialog.visibleInOverlay = false;
            }
            Text { text: "确定" }
        }
    }
    Component {
        id: cancel
        M.TextButton {
            objectName: "timeCancel"
            onClick: () => example.dialog.visibleInOverlay = false
            Text { text: "取消" }
        }
    }
    M.TimePickerDialog {
        id: pickerDialog
        objectName: "timePickerDialog"
        title: Label { text: "选择时间" }
        confirmButton: confirm
        dismissButton: cancel
        Loader {
            active: pickerDialog.visibleInOverlay
            sourceComponent: example.view
        }
    }
    M.VibrantTimePickerDialog {
        id: dialDialog
        objectName: "timeDialDialog"
        property bool inputMode: false
        confirmButton: confirm
        dismissButton: cancel
        modeToggleButton: M.IconButton {
            objectName: "timeSwitch"
            Accessible.name: dialDialog.inputMode ? "切换至表盘" : "切换至键盘输入"
            onClick: () => dialDialog.inputMode = !dialDialog.inputMode
            MaterialSymbol { text: dialDialog.inputMode ? "schedule" : "keyboard" }
        }
        Loader {
            active: dialDialog.visibleInOverlay
            sourceComponent: dialDialog.inputMode ? inputView : dialView
        }
    }
    Label {
        objectName: "timeResult"
        text: "当前时间：" + String(current.hour).padStart(2, "0") + ":" + String(current.minute).padStart(2, "0")
    }
}
