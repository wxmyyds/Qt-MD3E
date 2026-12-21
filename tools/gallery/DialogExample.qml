import QtQuick
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property color backdrop
    readonly property bool editing: settings.variant === "fullScreen"
    property bool reminders: false
    property string result: "尚未操作"
    spacing: 16

    function launch(host) {
        draft.checked = reminders;
        dialog.parent = host;
        dialog.open();
    }

    component Label: Text {
        color: Theme.colors.onSurface
        font.family: Typography.bodyLarge.family
        font.pixelSize: Typography.bodyLarge.pixelSize
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }
    Label {
        color: Theme.colors.onSurfaceVariant
        text: example.editing
            ? "全屏对话框覆盖整个紧凑窗口。宽窗口中，同一份内容以基本对话框显示。"
            : "基本对话框可用于确认、警示或快速选择。启用“必须选择操作才能关闭”后，按 Esc 或点击遮罩不会关闭对话框。"
    }
    Rectangle {
        id: preview
        Layout.fillWidth: true
        implicitHeight: 160
        radius: 24
        color: example.backdrop
        ColumnLayout {
            anchors.centerIn: parent
            spacing: 8
            M.Button {
                objectName: "openCompactDialog"
                Layout.alignment: Qt.AlignHCenter
                visible: example.editing
                text: "打开全屏对话框"
                onClicked: {
                    compact.active = true;
                    compact.item.show();
                    example.launch(compact.item.contentItem);
                }
            }
            M.Button {
                objectName: "openDialog"
                Layout.alignment: Qt.AlignHCenter
                text: example.editing ? "预览宽窗适配" : "打开基本对话框"
                variant: example.editing ? "tonal" : "filled"
                onClicked: example.launch(preview)
            }
        }
        M.Dialog {
            id: dialog
            objectName: "currentDialog"
            variant: example.settings.variant
            alert: !example.editing && example.settings.alert
            iconName: !example.editing && example.settings.withIcon ? "delete" : ""
            title: example.editing ? "活动提醒" : alert ? "永久删除所有通知？" : "清空通知列表？"
            supportingText: example.editing ? "活动开始前 15 分钟发送提醒。"
                : alert ? "删除后将无法恢复这些通知。" : "清空列表不会影响之后的活动提醒。"
            confirmText: example.editing ? "保存" : example.settings.longActions ? "确认删除列表中的所有活动通知"
                : alert ? "删除" : "清空"
            cancelText: example.editing ? "取消" : example.settings.confirmOnly ? ""
                : example.settings.longActions ? "返回并保留列表中的所有活动通知" : "取消"
            confirmEnabled: example.settings.confirmEnabled
            dismissOnClickOutside: !alert && example.settings.dismissOnClickOutside
            dirty: example.editing && draft.checked !== example.reminders
            discardTitle: "放弃更改？"
            discardText: "放弃更改"
            keepEditingText: "继续编辑"
            closeText: "关闭"
            LayoutMirroring.enabled: example.settings.rtl
            onAccepted: {
                if (example.editing)
                    example.reminders = draft.checked;
                else
                    example.result = "已确认";
            }
            onRejected: {
                if (example.editing)
                    draft.checked = example.reminders;
                else
                    example.result = "已取消";
            }
            onClosed: {
                if (parent !== preview) {
                    parent = preview;
                    compact.item.hide();
                }
            }
            Column {
                spacing: 12
                M.CheckBox {
                    id: draft
                    objectName: "dialogDraft"
                    visible: example.editing
                    width: parent.width
                    text: "接收活动提醒"
                }
                Repeater {
                    model: example.settings.longContent ? 24 : 0
                    delegate: Text {
                        required property int index
                        width: parent.width
                        text: "6 月 " + (index + 1) + " 日  10:00  线上读书会"
                        color: Theme.colors.onSurfaceVariant
                        font.family: Typography.bodyMedium.family
                        font.pixelSize: Typography.bodyMedium.pixelSize
                        wrapMode: Text.Wrap
                    }
                }
            }
        }
    }
    Label {
        objectName: "dialogResult"
        text: example.editing ? "已保存的活动提醒：" + (example.reminders ? "开启" : "关闭") : example.result
    }
    // 仅预览紧凑布局时创建窗口，等对话框退出完成后再隐藏。
    Loader {
        id: compact
        visible: false
        active: false
        sourceComponent: Window {
            objectName: "dialogCompactWindow"
            width: 400; height: 640
            title: "全屏对话框 · 紧凑窗口预览"
            color: Theme.colors.surface
            transientParent: example.Window.window
            modality: Qt.WindowModal
            onClosing: event => {
                event.accepted = false;
                dialog.reject();
            }
        }
    }
}
