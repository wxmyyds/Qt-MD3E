import QtQuick
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property color backdrop
    readonly property string year: String(new Date().getFullYear())
    spacing: 16
    component Label: Text {
        color: Theme.colors.onSurface
        font.family: Typography.bodyLarge.family
        font.pixelSize: Typography.bodyLarge.pixelSize
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }
    Label {
        text: "Date pickers 日期选择器"
        font.pixelSize: Typography.headlineSmall.pixelSize
    }
    Label {
        color: Theme.colors.onSurfaceVariant
        text: picker.docked ? "直接输入日期，或点击日历图标展开。按回车或移出焦点完成输入。"
            : picker.range ? "选择起止日期，或切换为手动输入。向下滚动可跨月选择。"
            : "左右滑动切换月份，点击年月选择年份。编辑图标可切换手动输入。"
    }
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 144
        radius: 24; color: example.backdrop
        M.DatePicker {
            id: picker
            objectName: "currentDatePicker"
            anchors.centerIn: parent
            width: Math.min(280, parent.width - 32)
            enabled: example.settings.enabled
            locale: Qt.locale(example.settings.english ? "en_US" : "zh_CN")
            variant: example.settings.variant
            selectionMode: !docked && example.settings.range ? "range" : "single"
            label: range ? "出行日期" : "活动日期"
            confirmText: range ? "保存" : "确定"
            cancelText: "取消"
            fieldBackgroundColor: example.backdrop
            minimumDate: example.settings.bounded ? example.year + "-01-01" : ""
            maximumDate: example.settings.bounded ? example.year + "-12-31" : ""
            LayoutMirroring.enabled: example.settings.rtl
            onSelectionModeChanged: endDate = ""
        }
        M.Button {
            objectName: "openDatePicker"
            anchors.centerIn: parent
            visible: !picker.docked
            enabled: picker.enabled
            text: picker.variant === "input" ? "输入日期" : "选择日期"
            iconName: picker.variant === "input" ? "edit" : "calendar_today"
            onClicked: picker.open()
        }
    }
    Connections {
        target: example.settings
        function onBoundedChanged() { if (!picker.valid) example.clear(); }
    }
    function clear() { picker.endDate = ""; picker.date = ""; }
    Label {
        objectName: "dateResult"
        text: "已提交：" + (picker.date || "未选择") + (picker.range && picker.endDate ? " 至 " + picker.endDate : "")
    }
    M.Button {
        objectName: "dateClear"
        text: "清空日期"; variant: "text"; enabled: picker.enabled && !!picker.date
        onClicked: example.clear()
    }
}
