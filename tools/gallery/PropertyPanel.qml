import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import MD3E.Color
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

    property string buttonVariant: "filled"
    property string buttonSize: "medium"
    property string buttonContentMode: "text"
    property string buttonEnabled: "true"
    property string iconButtonVariant: "filled"
    property string iconButtonShape: "circle"
    property string iconButtonSize: "medium"
    property string iconButtonIcon: "add"
    property string iconButtonSelected: "false"
    property string iconButtonEnabled: "true"

    spacing: 10

    Text {
        text: "属性"
        color: Appearance.colors.colOnSurface
        font.family: Typography.titleMedium.family
        font.pixelSize: Typography.titleMedium.pixelSize
        font.weight: Font.DemiBold
    }
    Text {
        text: "页面：" + root.pageId
        color: Appearance.colors.colOnSurfaceVariant
        font.family: Typography.bodySmall.family
        font.pixelSize: Typography.bodySmall.pixelSize
    }
    Text {
        text: "主题模式：" + (Theme.dark ? "深色" : "浅色")
        color: Appearance.colors.colOnSurfaceVariant
        font.family: Typography.bodySmall.family
        font.pixelSize: Typography.bodySmall.pixelSize
    }
    Text {
        text: "配色方案：" + Theme.themeScheme
        color: Appearance.colors.colOnSurfaceVariant
        font.family: Typography.bodySmall.family
        font.pixelSize: Typography.bodySmall.pixelSize
    }
    Text {
        text: "种子颜色：" + Theme.seedColor.toString()
        color: Appearance.colors.colOnSurfaceVariant
        font.family: Typography.bodySmall.family
        font.pixelSize: Typography.bodySmall.pixelSize
    }
    Text {
        text: "色彩规范：" + Theme.colorSpec
        color: Appearance.colors.colOnSurfaceVariant
        font.family: Typography.bodySmall.family
        font.pixelSize: Typography.bodySmall.pixelSize
    }

    ColumnLayout {
        visible: root.pageId === "StateLayer"
        Layout.fillWidth: true
        spacing: 6

        Text {
            text: "状态开关"
            color: Appearance.colors.colOnSurface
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

        Text {
            text: "变体"
            color: Appearance.colors.colOnSurface
            font.family: Typography.titleSmall.family
            font.pixelSize: Typography.titleSmall.pixelSize
        }
        Repeater {
            model: ["filled", "tonal", "outlined", "text"]
            delegate: MD3EComponents.Button {
                Layout.fillWidth: true
                text: (root.buttonVariant === modelData ? "● " : "○ ") + modelData
                variant: root.buttonVariant === modelData ? "filled" : "text"
                onClicked: root.buttonVariant = modelData
            }
        }
        Text {
            text: "尺寸"
            color: Appearance.colors.colOnSurface
            font.family: Typography.titleSmall.family
            font.pixelSize: Typography.titleSmall.pixelSize
            Layout.topMargin: 6
        }
        Repeater {
            model: ["small", "medium", "large", "extraLarge"]
            delegate: MD3EComponents.Button {
                Layout.fillWidth: true
                text: (root.buttonSize === modelData ? "● " : "○ ") + modelData
                variant: root.buttonSize === modelData ? "filled" : "text"
                onClicked: root.buttonSize = modelData
            }
        }
        Text {
            text: "内容模式"
            color: Appearance.colors.colOnSurface
            font.family: Typography.titleSmall.family
            font.pixelSize: Typography.titleSmall.pixelSize
            Layout.topMargin: 6
        }
        Repeater {
            model: [
                { value: "text", label: "纯文本" },
                { value: "iconText", label: "图标 + 文字" },
                { value: "iconOnly", label: "仅图标" }
            ]
            delegate: MD3EComponents.Button {
                Layout.fillWidth: true
                text: (root.buttonContentMode === modelData.value ? "● " : "○ ") + modelData.label
                variant: root.buttonContentMode === modelData.value ? "filled" : "text"
                onClicked: root.buttonContentMode = modelData.value
            }
        }
        MD3EComponents.Button {
            Layout.fillWidth: true
            text: (root.buttonEnabled === "true" ? "开" : "关") + " · 启用"
            variant: root.buttonEnabled === "true" ? "filled" : "text"
            onClicked: root.buttonEnabled = root.buttonEnabled === "true" ? "false" : "true"
        }
    }

    ColumnLayout {
        visible: root.pageId === "IconButton"
        Layout.fillWidth: true
        spacing: 6

        Text {
            text: "变体"
            color: Appearance.colors.colOnSurface
            font.family: Typography.titleSmall.family
            font.pixelSize: Typography.titleSmall.pixelSize
        }
        Repeater {
            model: ["filled", "tonal", "outlined", "standard"]
            delegate: MD3EComponents.Button {
                Layout.fillWidth: true
                text: (root.iconButtonVariant === modelData ? "● " : "○ ") + modelData
                variant: root.iconButtonVariant === modelData ? "filled" : "text"
                onClicked: root.iconButtonVariant = modelData
            }
        }
        Text {
            text: "外形"
            color: Appearance.colors.colOnSurface
            font.family: Typography.titleSmall.family
            font.pixelSize: Typography.titleSmall.pixelSize
            Layout.topMargin: 6
        }
        Repeater {
            model: ["circle", "square"]
            delegate: MD3EComponents.Button {
                Layout.fillWidth: true
                text: (root.iconButtonShape === modelData ? "● " : "○ ") + modelData
                variant: root.iconButtonShape === modelData ? "filled" : "text"
                onClicked: root.iconButtonShape = modelData
            }
        }
        Text {
            text: "尺寸"
            color: Appearance.colors.colOnSurface
            font.family: Typography.titleSmall.family
            font.pixelSize: Typography.titleSmall.pixelSize
            Layout.topMargin: 6
        }
        Repeater {
            model: ["small", "medium", "large", "extraLarge"]
            delegate: MD3EComponents.Button {
                Layout.fillWidth: true
                text: (root.iconButtonSize === modelData ? "● " : "○ ") + modelData
                variant: root.iconButtonSize === modelData ? "filled" : "text"
                onClicked: root.iconButtonSize = modelData
            }
        }
        Text {
            text: "图标"
            color: Appearance.colors.colOnSurface
            font.family: Typography.titleSmall.family
            font.pixelSize: Typography.titleSmall.pixelSize
            Layout.topMargin: 6
        }
        Repeater {
            model: ["add", "favorite_border", "settings", "close"]
            delegate: MD3EComponents.Button {
                Layout.fillWidth: true
                text: (root.iconButtonIcon === modelData ? "● " : "○ ") + modelData
                variant: root.iconButtonIcon === modelData ? "filled" : "text"
                onClicked: root.iconButtonIcon = modelData
            }
        }
        MD3EComponents.Button {
            Layout.fillWidth: true
            Layout.topMargin: 6
            text: (root.iconButtonSelected === "true" ? "开" : "关") + " · 选中"
            variant: root.iconButtonSelected === "true" ? "filled" : "text"
            onClicked: root.iconButtonSelected = root.iconButtonSelected === "true" ? "false" : "true"
        }
        MD3EComponents.Button {
            Layout.fillWidth: true
            text: (root.iconButtonEnabled === "true" ? "开" : "关") + " · 启用"
            variant: root.iconButtonEnabled === "true" ? "filled" : "text"
            onClicked: root.iconButtonEnabled = root.iconButtonEnabled === "true" ? "false" : "true"
        }
    }

    Text {
        visible: Theme.errorString.length > 0
        text: "错误：" + Theme.errorString
        color: Appearance.colors.colError
        font.family: Typography.bodySmall.family
        font.pixelSize: Typography.bodySmall.pixelSize
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }
}
