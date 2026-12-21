import QtQuick
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property color backdrop
    spacing: 16

    component Label: Text {
        color: Theme.colors.onSurface
        font.family: Typography.bodyLarge.family
        font.pixelSize: Typography.bodyLarge.pixelSize
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }
    Label {
        text: "Time pickers 时间选择器"
        font.pixelSize: Typography.headlineSmall.pixelSize
    }
    Label {
        color: Theme.colors.onSurfaceVariant
        text: picker.modal
            ? (picker.variant === "dial" ? "表盘仅支持模态对话框。" : "打开对话框修改时间。") + "确定后提交，取消则保留原时间。"
            : picker.variant === "scroll" ? "滚动选择小时和分钟，选择后立即提交。"
            : "直接输入小时和分钟，有效时间立即提交。"
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: picker.modal ? 144 : picker.implicitHeight + 32
        radius: 24
        color: example.backdrop
        M.TimePicker {
            id: picker
            objectName: "currentTimePicker"
            anchors.centerIn: parent
            width: Math.min(implicitWidth, parent.width)
            variant: example.settings.variant
            modal: variant === "dial" || example.settings.modal
            hourCycle: example.settings.hourCycle
            time: "19:05"
            enabled: example.settings.enabled
            locale: Qt.locale(example.settings.english ? "en_US" : "zh_CN")
            LayoutMirroring.enabled: example.settings.rtl
        }
        M.Button {
            objectName: "openTimePicker"
            anchors.centerIn: parent
            visible: picker.modal
            enabled: picker.enabled
            text: picker.variant === "input" ? "输入时间" : "选择时间"
            iconName: picker.variant === "input" ? "edit" : "schedule"
            onClicked: picker.open()
        }
    }
    Label {
        objectName: "timeResult"
        text: "已提交：" + picker.time
    }
}
