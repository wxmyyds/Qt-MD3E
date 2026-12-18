import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import MD3E.Color
import MD3E.Theme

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
    property string buttonIcon: "add"
    property string buttonEnabled: "true"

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
            delegate: Button {
                Layout.fillWidth: true
                text: (root[modelData.key] === "true" ? "开 · " : "关 · ") + modelData.label
                highlighted: root[modelData.key] === "true"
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
            model: ["filled", "tonal", "text"]
            delegate: Button {
                Layout.fillWidth: true
                text: (root.buttonVariant === modelData ? "● " : "○ ") + modelData
                highlighted: root.buttonVariant === modelData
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
            delegate: Button {
                Layout.fillWidth: true
                text: (root.buttonSize === modelData ? "● " : "○ ") + modelData
                highlighted: root.buttonSize === modelData
                onClicked: root.buttonSize = modelData
            }
        }
        Button {
            Layout.fillWidth: true
            Layout.topMargin: 6
            text: (root.buttonIcon !== "" ? "开" : "关") + " · 图标"
            highlighted: root.buttonIcon !== ""
            onClicked: root.buttonIcon = root.buttonIcon !== "" ? "" : (root.buttonSize === "large" || root.buttonSize === "extraLarge" ? "shopping_cart" : "add")
        }
        Button {
            Layout.fillWidth: true
            text: (root.buttonEnabled === "true" ? "开" : "关") + " · 启用"
            highlighted: root.buttonEnabled === "true"
            onClicked: root.buttonEnabled = root.buttonEnabled === "true" ? "false" : "true"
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
