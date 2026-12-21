import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property color backdrop
    spacing: 16

    Text {
        text: "CheckBox 复选框"
        color: Theme.colors.onSurface
        font.family: Typography.headlineSmall.family
        font.pixelSize: Typography.headlineSmall.pixelSize
    }
    Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        text: "点击方框或标签切换，也可以聚焦后按空格或回车。"
        color: Theme.colors.onSurfaceVariant
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: current.implicitHeight + 64
        color: example.backdrop
        radius: 24
        M.CheckBox {
            id: current
            objectName: "currentCheckBox"
            anchors.centerIn: parent
            text: example.settings.showLabel ? Accessible.name : ""
            Accessible.name: "接收活动提醒"
            Accessible.description: error ? "请选择是否接收活动提醒" : ""
            error: example.settings.error
            enabled: example.settings.enabled
            LayoutMirroring.enabled: example.settings.rtl
            tristate: true
            checkState: example.settings.checkState
            onClicked: example.settings.checkState = checkState
        }
    }
    Text {
        text: "通知类型"
        color: Theme.colors.onSurface
        font.family: Typography.titleMedium.family
        font.pixelSize: Typography.titleMedium.pixelSize
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: options.implicitHeight + 32
        color: example.backdrop
        radius: 24
        Controls.ButtonGroup { id: notifications; exclusive: false }
        ColumnLayout {
            id: options
            anchors.centerIn: parent
            width: parent.width - 32
            spacing: 0
            LayoutMirroring.enabled: example.settings.rtl
            LayoutMirroring.childrenInherit: true
            M.CheckBox {
                objectName: "checkBoxAll"
                Layout.fillWidth: true
                text: "全部通知"
                tristate: true
                checkState: notifications.checkState
                onClicked: notifications.checkState = checkState
            }
            Repeater {
                model: ["活动开始", "日程变更", "报名截止"]
                delegate: M.CheckBox {
                    required property string modelData
                    required property int index
                    objectName: "checkBoxChild-" + index
                    Layout.fillWidth: true
                    Layout.leftMargin: 32
                    text: modelData
                    checked: index === 0
                    Controls.ButtonGroup.group: notifications
                }
            }
        }
    }
    Text {
        Layout.fillWidth: true
        wrapMode: Text.Wrap
        color: Theme.colors.onSurfaceVariant
        text: "部分通知已选时，点击“全部通知”可全选，再次点击可清空。"
    }
}
