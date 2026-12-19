import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import MD3E.Color
import MD3E.Theme
import MD3E.Components as MD3EComponents

// 主题模式、种子颜色、配色方案与引擎控制，直接写入真实的 MD3E.Theme 单例。
ColumnLayout {
    id: root

    spacing: 10

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        MD3EComponents.Button {
            Layout.fillWidth: true
            text: "浅色"
            variant: !Theme.dark ? "filled" : "text"
            onClicked: Theme.setThemeMode("light")
        }
        MD3EComponents.Button {
            Layout.fillWidth: true
            text: "深色"
            variant: Theme.dark ? "filled" : "text"
            onClicked: Theme.setThemeMode("dark")
        }
    }

    Text {
        text: "种子颜色"
        color: Appearance.colors.colOnSurfaceVariant
        font.family: Typography.labelMedium.family
        font.pixelSize: Typography.labelMedium.pixelSize
    }
    TextField {
        id: seedField
        Layout.fillWidth: true
        text: Theme.seedColor.toString()
        selectByMouse: true
        onEditingFinished: {
            const c = Qt.color(text);
            if (c.valid)
                Theme.setSeedColor(c);
        }
    }
    RowLayout {
        Layout.fillWidth: true
        spacing: 8
        Repeater {
            model: ["#669cb1", "#6750a4", "#b3261e", "#006e1c", "#7d5260"]
            delegate: Rectangle {
                Layout.preferredWidth: 28
                Layout.preferredHeight: 28
                radius: 14
                color: modelData
                border.width: seedField.text.toLowerCase() === modelData ? 2 : 0
                border.color: Appearance.colors.colOnSurface
                MouseArea {
                    anchors.fill: parent
                    onClicked: Theme.setSeedColor(modelData)
                }
            }
        }
    }

    Text {
        text: "配色方案"
        color: Appearance.colors.colOnSurfaceVariant
        font.family: Typography.labelMedium.family
        font.pixelSize: Typography.labelMedium.pixelSize
    }
    ComboBox {
        Layout.fillWidth: true
        model: Theme.schemeNames
        currentIndex: Math.max(0, Theme.schemeNames.indexOf(Theme.themeScheme))
        onActivated: Theme.setThemeScheme(currentText)
    }

    Text {
        text: "色彩规范"
        color: Appearance.colors.colOnSurfaceVariant
        font.family: Typography.labelMedium.family
        font.pixelSize: Typography.labelMedium.pixelSize
    }
    RowLayout {
        Layout.fillWidth: true
        spacing: 8
        MD3EComponents.Button {
            Layout.fillWidth: true
            text: "2021"
            variant: Theme.colorSpec === 2021 ? "filled" : "text"
            onClicked: Theme.setColorSpec(2021)
        }
        MD3EComponents.Button {
            Layout.fillWidth: true
            text: "2025"
            variant: Theme.colorSpec === 2025 ? "filled" : "text"
            onClicked: Theme.setColorSpec(2025)
        }
    }

    Text {
        text: "引擎：" + Theme.engineName
        color: Appearance.colors.colOnSurfaceVariant
        font.family: Typography.labelSmall.family
        font.pixelSize: Typography.labelSmall.pixelSize
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }
    RowLayout {
        Layout.fillWidth: true
        spacing: 8
        Repeater {
            model: Theme.availableEngines
            delegate: MD3EComponents.Button {
                Layout.fillWidth: true
                text: modelData
                variant: Theme.engineName.toLowerCase().indexOf(modelData.toLowerCase()) !== -1 ? "filled" : "text"
                onClicked: Theme.setColorEngineName(modelData)
            }
        }
    }
    MD3EComponents.Button {
        Layout.fillWidth: true
        text: "重置主题"
        variant: "tonal"
        onClicked: Theme.reset()
    }
}
