pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Icons
import MD3E.Components as M

ColumnLayout {
    id: example
    objectName: "currentDialog"
    required property QtObject settings
    required property color backdrop
    readonly property bool fullScreen: settings.variant === "fullScreen"
    readonly property bool dirty: draftReminders !== reminders
    property bool alertOpen: false
    property bool openedOnce: false
    function canRelease() { return !openedOnce; }
    property bool reminders: false
    property bool draftReminders: false
    property string result: "尚未操作"
    spacing: 16

    component Label: Text {
        color: Theme.colors.onSurface
        font.family: Typography.bodyLarge.family
        font.pixelSize: Typography.bodyLarge.pixelSize
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }

    Label {
        color: Theme.colors.onSurfaceVariant
        text: example.fullScreen ? "更改提醒设置后，选择保存，或关闭并放弃更改。"
            : "清空通知前先确认。可在属性面板中调整操作按钮和关闭方式。"
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 144
        radius: 24
        color: example.backdrop
        M.FilledTonalButton {
            objectName: "openDialog"
            anchors.centerIn: parent
            onClick: () => {
                example.openedOnce = true;
                if (example.fullScreen) {
                    example.draftReminders = example.reminders;
                    editor.open();
                } else {
                    example.alertOpen = true;
                }
            }
            MaterialSymbol { text: example.fullScreen ? "edit_note" : "delete" }
            Text { text: example.fullScreen ? "打开全屏对话框" : "打开基本对话框" }
        }
    }

    M.AlertDialog {
        objectName: "alertDialog"
        visibleInOverlay: example.alertOpen
        LayoutMirroring.enabled: example.settings.rtl
        icon: example.settings.withIcon ? iconSlot : null
        title: Text { objectName: "dialogTitle"; text: "清空活动通知？" }
        text: example.settings.longContent ? notifications : description
        confirmButton: M.TextButton {
            objectName: "dialogConfirm"
            enabled: example.settings.confirmEnabled
            onClick: () => {
                example.result = "已确认";
                example.alertOpen = false;
            }
            Text { text: example.settings.longActions ? "Clear all activity notifications" : "清空" }
        }
        dismissButton: example.settings.confirmOnly ? null : cancelSlot
        properties: QtObject {
            property bool dismissOnBackPress: !example.settings.alert
            property bool dismissOnClickOutside: example.settings.dismissOnClickOutside && !example.settings.alert
        }
        onDismissRequest: () => example.cancelAlert()
    }
    Component {
        id: iconSlot
        MaterialSymbol { objectName: "dialogIcon"; text: "delete" }
    }
    Component {
        id: description
        Text { objectName: "dialogText"; text: "此操作无法撤销，不会影响今后的提醒。" }
    }
    Component {
        id: notifications
        Flickable {
            objectName: "dialogNotifications"
            width: parent.width
            implicitHeight: Math.min(180, contentHeight)
            contentWidth: width
            contentHeight: details.implicitHeight
            clip: true
            Label {
                id: details
                width: parent.width
                text: "活动提醒：线上读书会将在 15 分钟后开始。\n".repeat(16)
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodyMedium.family
                font.pixelSize: Typography.bodyMedium.pixelSize
            }
        }
    }
    function cancelAlert() {
        result = "已取消";
        alertOpen = false;
    }
    Component {
        id: cancelSlot
        M.TextButton {
            objectName: "dialogCancel"
            onClick: () => example.cancelAlert()
            Text { text: example.settings.longActions ? "Keep existing notifications" : "取消" }
        }
    }

    Popup {
        id: editor
        objectName: "dialogPanel"
        parent: Overlay.overlay
        width: parent.width
        height: parent.height
        padding: 0
        modal: true
        dim: false
        focus: true
        closePolicy: Popup.NoAutoClose
        background: Rectangle { color: Theme.colors.surface }
        function requestClose() {
            if (example.dirty) discard.visibleInOverlay = true;
            else close();
        }
        onOpened: {
            dialogScroll.contentY = 0;
            closeButton.forceActiveFocus();
        }
        contentItem: ColumnLayout {
            spacing: 0
            LayoutMirroring.enabled: example.settings.rtl
            LayoutMirroring.childrenInherit: true
            Keys.onEscapePressed: editor.requestClose()
            Accessible.role: Accessible.Dialog
            Accessible.name: "活动提醒"
            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: Appearance.dialog.headerHeight
                Layout.leftMargin: 12
                Layout.rightMargin: 12
                M.IconButton {
                    id: closeButton
                    objectName: "dialogClose"
                    Accessible.name: "关闭"
                    onClick: () => editor.requestClose()
                    MaterialSymbol { text: "close" }
                }
                Label {
                    text: "活动提醒"
                    font.family: Typography.titleLarge.family
                    font.pixelSize: Typography.titleLarge.pixelSize
                }
                M.TextButton {
                    objectName: "dialogSave"
                    onClick: () => {
                        example.reminders = example.draftReminders;
                        editor.close();
                    }
                    Text { text: "保存" }
                }
            }
            M.HorizontalDivider { Layout.fillWidth: true }
            Flickable {
                id: dialogScroll
                objectName: "dialogScroll"
                Layout.fillWidth: true
                Layout.fillHeight: true
                contentWidth: width
                contentHeight: dialogColumn.implicitHeight + 32
                clip: true
                ColumnLayout {
                    id: dialogColumn
                    width: dialogScroll.width - 32
                    x: 16; y: 16
                    spacing: 12
                    RowLayout {
                        M.Checkbox {
                            objectName: "dialogDraft"
                            Accessible.name: reminderLabel.text
                            checked: example.draftReminders
                            onCheckedChange: value => example.draftReminders = value
                        }
                        Label { id: reminderLabel; text: "活动开始前 15 分钟发送提醒" }
                    }
                    Repeater {
                        model: example.settings.longContent ? 32 : 0
                        delegate: Label {
                            required property int index
                            text: "第 " + (index + 1) + " 场   10:00   线上读书会"
                            color: Theme.colors.onSurfaceVariant
                        }
                    }
                }
            }
        }
    }
    M.BasicAlertDialog {
        id: discard
        objectName: "discardDialog"
        onOpenedChanged: if (opened) keepEditing.forceActiveFocus()
        Rectangle {
            width: 320
            height: prompt.implicitHeight + 48
            radius: M.AlertDialogDefaults.shape
            color: M.AlertDialogDefaults.containerColor
            ColumnLayout {
                id: prompt
                anchors.fill: parent
                anchors.margins: 24
                spacing: 16
                LayoutMirroring.enabled: example.settings.rtl
                LayoutMirroring.childrenInherit: true
                Label {
                    text: "放弃更改？"
                    font.family: Typography.headlineSmall.family
                    font.pixelSize: Typography.headlineSmall.pixelSize
                }
                Label { text: "未保存的活动提醒修改将丢失。"; color: Theme.colors.onSurfaceVariant }
                RowLayout {
                    Layout.alignment: Qt.AlignRight
                    M.TextButton {
                        id: keepEditing
                        objectName: "dialogKeepEditing"
                        onClick: () => discard.visibleInOverlay = false
                        Text { text: "继续编辑" }
                    }
                    M.TextButton {
                        objectName: "dialogDiscard"
                        onClick: () => {
                            example.draftReminders = example.reminders;
                            discard.visibleInOverlay = false;
                            editor.close();
                        }
                        Text { text: "放弃更改" }
                    }
                }
            }
        }
    }
    Label {
        objectName: "dialogResult"
        text: example.fullScreen ? "活动提醒：" + (example.reminders ? "开启" : "关闭") : example.result
    }
}
