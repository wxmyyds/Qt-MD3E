import QtQuick
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property color backdrop
    property bool reminders: false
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
        text: dialog.fullScreen
            ? "全屏对话框覆盖当前窗口。修改活动提醒后，点击关闭可选择继续编辑或放弃更改。"
            : "基本对话框可用于确认、警示或快速选择。启用“必须选择操作才能关闭”后，按 Esc 或点击遮罩不会关闭对话框。"
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 160
        radius: 24
        color: example.backdrop
        M.Button {
            objectName: "openDialog"
            anchors.centerIn: parent
            text: dialog.fullScreen ? "打开全屏对话框" : "打开基本对话框"
            onClicked: {
                draft.checked = example.reminders;
                dialog.open();
            }
        }
        M.Dialog {
            id: dialog
            objectName: "currentDialog"
            variant: example.settings.variant
            alert: !fullScreen && example.settings.alert
            iconName: !fullScreen && example.settings.withIcon ? "delete" : ""
            title: fullScreen ? "活动提醒" : alert ? "永久删除所有通知？" : "清空通知列表？"
            supportingText: fullScreen ? "活动开始前 15 分钟发送提醒。"
                : alert ? "删除后将无法恢复这些通知。" : "清空列表不会影响之后的活动提醒。"
            confirmText: fullScreen ? "保存" : example.settings.longActions ? "确认删除列表中的所有活动通知"
                : alert ? "删除" : "清空"
            cancelText: fullScreen ? "取消" : example.settings.confirmOnly ? ""
                : example.settings.longActions ? "返回并保留列表中的所有活动通知" : "取消"
            confirmEnabled: example.settings.confirmEnabled
            dismissOnClickOutside: !fullScreen && !alert && example.settings.dismissOnClickOutside
            dirty: fullScreen && draft.checked !== example.reminders
            discardTitle: "放弃更改？"
            discardText: "放弃更改"
            keepEditingText: "继续编辑"
            closeText: "关闭"
            LayoutMirroring.enabled: example.settings.rtl
            onAccepted: {
                if (fullScreen)
                    example.reminders = draft.checked;
                else
                    example.result = "已确认";
            }
            onRejected: {
                if (fullScreen)
                    draft.checked = example.reminders;
                else
                    example.result = "已取消";
            }
            Column {
                spacing: 12
                M.CheckBox {
                    id: draft
                    objectName: "dialogDraft"
                    visible: dialog.fullScreen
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
        text: dialog.fullScreen ? "已保存的活动提醒：" + (example.reminders ? "开启" : "关闭") : example.result
    }
}
