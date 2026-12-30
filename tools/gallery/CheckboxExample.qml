pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as M

ColumnLayout {
    id: example
    required property QtObject settings
    required property color backdrop
    readonly property var notifications: ["活动开始", "日程变更", "报名截止"]
    property var selected: [0]
    function canRelease() { return selected.length === 1 && selected[0] === 0; }
    enabled: visible
    spacing: 16
    LayoutMirroring.enabled: settings.rtl
    LayoutMirroring.childrenInherit: true

    component Label: Text {
        id: caption
        required property Item control
        signal activate()
        text: control.Accessible.name
        color: Theme.colors.onSurface
        opacity: enabled ? 1 : Appearance.checkBox.disabledOpacity
        font.family: Typography.bodyLarge.family
        font.pixelSize: Typography.bodyLarge.pixelSize
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignLeft
        Layout.preferredHeight: control.height
        Accessible.ignored: true
        MouseArea {
            anchors.fill: parent
            onClicked: {
                caption.control.forceActiveFocus(Qt.MouseFocusReason);
                caption.activate();
            }
        }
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
        RowLayout {
            anchors.centerIn: parent
            enabled: example.settings.enabled
            spacing: 4
            M.TriStateCheckbox {
                id: current
                objectName: "currentCheckbox"
                Accessible.name: "接收活动提醒"
                Accessible.description: example.settings.error ? "请选择是否接收活动提醒" : ""
                state: example.settings.checkState === Qt.PartiallyChecked ? M.ToggleableState.Indeterminate
                    : example.settings.checkState === Qt.Checked ? M.ToggleableState.On : M.ToggleableState.Off
                onClick: () => example.settings.checkState = state === M.ToggleableState.On ? Qt.Unchecked : Qt.Checked
                colors: M.CheckboxColors {
                    checkedCheckmarkColor: example.settings.error ? Theme.colors.onError : Theme.colors.onPrimary
                    checkedBoxColor: example.settings.error ? Theme.colors.error : Theme.colors.primary
                    checkedBorderColor: checkedBoxColor
                    uncheckedBorderColor: example.settings.error ? Theme.colors.error : Theme.colors.onSurfaceVariant
                }
            }
            Label {
                objectName: "currentCheckboxLabel"
                visible: example.settings.showLabel
                color: example.settings.error ? Theme.colors.error : Theme.colors.onSurface
                control: current
                onActivate: current.onClick()
            }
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
        ColumnLayout {
            id: options
            anchors.centerIn: parent
            width: parent.width - 32
            spacing: 0
            RowLayout {
                Layout.fillWidth: true
                spacing: 4
                M.TriStateCheckbox {
                    id: all
                    objectName: "checkBoxAll"
                    Accessible.name: "全部通知"
                    state: !example.selected.length ? M.ToggleableState.Off
                        : example.selected.length === example.notifications.length ? M.ToggleableState.On : M.ToggleableState.Indeterminate
                    onClick: () => example.selected = state === M.ToggleableState.On ? [] : example.notifications.map((_, i) => i)
                }
                Label {
                    objectName: "checkBoxAllLabel"
                    Layout.fillWidth: true
                    control: all
                    onActivate: all.onClick()
                }
            }
            Repeater {
                model: example.notifications
                delegate: RowLayout {
                    id: row
                    required property string modelData
                    required property int index
                    Layout.fillWidth: true
                    Layout.leftMargin: 32
                    spacing: 4
                    M.Checkbox {
                        id: option
                        objectName: "checkBoxChild-" + row.index
                        Accessible.name: row.modelData
                        checked: example.selected.includes(row.index)
                        onCheckedChange: value => example.selected = value
                            ? example.selected.concat(row.index) : example.selected.filter(i => i !== row.index)
                    }
                    Label {
                        objectName: "checkBoxLabel-" + row.index
                        Layout.fillWidth: true
                        control: option
                        onActivate: option.onCheckedChange(!option.checked)
                    }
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
