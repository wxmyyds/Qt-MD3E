import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as MD3EComponents

// 属性调试面板：展示当前页面与主题状态，并提供交互状态开关。
ColumnLayout {
    id: root

    property string pageId: "tokens"
    property string stateHovered: "false"
    property string stateFocused: "false"
    property string statePressed: "false"
    property string stateSelected: "false"
    property string stateSelectedEnabled: "false"
    property string stateDisabled: "false"

    required property QtObject button
    required property QtObject iconButton

    spacing: 10

    Text {
        text: "属性"
        color: Theme.colors.onSurface
        font.family: Typography.titleMedium.family
        font.pixelSize: Typography.titleMedium.pixelSize
        font.weight: Font.DemiBold
    }
    Text {
        text: "页面：" + root.pageId
        color: Theme.colors.onSurfaceVariant
        font.family: Typography.bodySmall.family
        font.pixelSize: Typography.bodySmall.pixelSize
    }
    Text {
        text: "主题模式：" + (Theme.dark ? "深色" : "浅色")
        color: Theme.colors.onSurfaceVariant
        font.family: Typography.bodySmall.family
        font.pixelSize: Typography.bodySmall.pixelSize
    }
    Text {
        text: "配色方案：" + Theme.themeScheme
        color: Theme.colors.onSurfaceVariant
        font.family: Typography.bodySmall.family
        font.pixelSize: Typography.bodySmall.pixelSize
    }
    Text {
        text: "种子颜色：" + Theme.seedColor.toString()
        color: Theme.colors.onSurfaceVariant
        font.family: Typography.bodySmall.family
        font.pixelSize: Typography.bodySmall.pixelSize
    }
    Text {
        text: "色彩规范：" + Theme.colorSpec
        color: Theme.colors.onSurfaceVariant
        font.family: Typography.bodySmall.family
        font.pixelSize: Typography.bodySmall.pixelSize
    }

    ColumnLayout {
        visible: root.pageId === "StateLayer"
        Layout.fillWidth: true
        spacing: 6

        Text {
            text: "状态开关"
            color: Theme.colors.onSurface
            font.family: Typography.titleSmall.family
            font.pixelSize: Typography.titleSmall.pixelSize
        }
        Repeater {
            model: [
                { label: "悬停", key: "stateHovered" },
                { label: "聚焦", key: "stateFocused" },
                { label: "按下", key: "statePressed" },
                { label: "选中", key: "stateSelected" },
                { label: "可选中", key: "stateSelectedEnabled" },
                { label: "禁用", key: "stateDisabled" }
            ]
            delegate: MD3EComponents.Button {
                required property var modelData
                Layout.fillWidth: true
                text: (root[modelData.key] === "true" ? "开 · " : "关 · ") + modelData.label
                variant: root[modelData.key] === "true" ? "filled" : "text"
                onClicked: root[modelData.key] = root[modelData.key] === "true" ? "false" : "true"
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "Button"
        Layout.fillWidth: true
        spacing: 6

        MD3EComponents.Button {
            objectName: "toggleMode"
            Layout.fillWidth: true
            text: root.button.variant === "text" ? "文字样式不支持切换" : "切换按钮"
            enabled: root.button.variant !== "text"
            checkable: true
            checked: root.button.toggle
            onToggled: root.button.toggle = checked
        }
        MD3EComponents.Button {
            objectName: "squareMode"
            Layout.fillWidth: true
            text: "方形外观"
            checkable: true
            checked: root.button.shape === "square"
            onToggled: root.button.shape = checked ? "square" : "round"
        }
        MD3EComponents.Button {
            objectName: "leadingIcon"
            Layout.fillWidth: true
            text: "前置图标"
            checkable: true
            checked: root.button.withIcon
            onToggled: root.button.withIcon = checked
        }
        MD3EComponents.Button {
            objectName: "enablePreview"
            Layout.fillWidth: true
            text: "启用预览"
            checkable: true
            checked: root.button.enabled
            onToggled: root.button.enabled = checked
        }
    }

    ColumnLayout {
        visible: root.pageId === "IconButton"
        Layout.fillWidth: true
        spacing: 6

        MD3EComponents.Button {
            objectName: "iconToggleMode"
            Layout.fillWidth: true
            text: "切换按钮"
            checkable: true
            checked: root.iconButton.toggle
            onToggled: root.iconButton.toggle = checked
        }
        MD3EComponents.Button {
            objectName: "iconSquareMode"
            Layout.fillWidth: true
            text: "方形外观"
            checkable: true
            checked: root.iconButton.shape === "square"
            onToggled: root.iconButton.shape = checked ? "square" : "round"
        }
        MD3EComponents.Button {
            objectName: "iconEnablePreview"
            Layout.fillWidth: true
            text: "启用预览"
            checkable: true
            checked: root.iconButton.enabled
            onToggled: root.iconButton.enabled = checked
        }
        RowLayout {
            Layout.fillWidth: true
            Repeater {
                model: root.iconButton.actions
                delegate: MD3EComponents.Button {
                    required property var modelData
                    required property int index
                    objectName: "action-" + modelData.icon
                    Layout.fillWidth: true
                    text: modelData.label
                    size: "extraSmall"
                    variant: root.iconButton.actionIndex === index ? "tonal" : "text"
                    onClicked: root.iconButton.actionIndex = index
                }
            }
        }
    }

    Text {
        visible: Theme.errorString.length > 0
        text: "错误：" + Theme.errorString
        color: Theme.colors.error
        font.family: Typography.bodySmall.family
        font.pixelSize: Typography.bodySmall.pixelSize
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }
}
