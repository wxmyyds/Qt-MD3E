import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import MD3E.Color
import MD3E.Theme
import MD3E.Components
import MD3E.Components as MD3EComponents

// 显示当前选中组件的预览。每个条目都直接渲染真实的组件库组件，
// 没有仅供预览的实现。组件可直接在预览区交互。
Item {
    id: root

    property string pageId: "tokens"
    property bool previewHovered: false
    property bool previewFocused: false
    property bool previewPressed: false
    property bool previewSelected: false
    property bool previewSelectedEnabled: false
    property bool previewDisabled: false

    property string buttonVariant: "filled"
    property string buttonSize: "medium"
    property string buttonIcon: "add"
    property bool buttonEnabled: true
    property string iconButtonVariant: "filled"
    property string iconButtonShape: "circle"
    property string iconButtonSize: "medium"
    property string iconButtonIcon: "add"
    property bool iconButtonSelected: false
    property bool iconButtonEnabled: true

    ScrollView {
        anchors.fill: parent
        clip: true
        contentWidth: availableWidth

        ColumnLayout {
            visible: root.pageId === "tokens"
            width: parent.width
            spacing: 16

            Text {
                text: "MD3E 设计令牌"
                color: Appearance.colors.colOnSurface
                font.family: Typography.headlineSmall.family
                font.pixelSize: Typography.headlineSmall.pixelSize
            }

            // 实时调色板语义角色。
            Flow {
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: ["colPrimary", "colOnPrimary", "colPrimaryContainer",
                            "colOnPrimaryContainer", "colSecondary", "colTertiary",
                            "colSurfaceContainerLow", "colSurfaceContainer",
                            "colSurfaceContainerHigh", "colSurfaceContainerHighest",
                            "colOnSurface", "colOnSurfaceVariant", "colOutline",
                            "colOutlineVariant", "colError", "colLayer0",
                            "colLayer1", "colLayer2", "colLayer3", "colLayer4"]

                    delegate: ColumnLayout {
                        spacing: 4
                        Rectangle {
                            Layout.preferredWidth: 120
                            Layout.preferredHeight: 56
                            radius: Appearance.rounding.normal
                            color: Appearance.colors[modelData]
                            border.width: 0
                        }
                        Text {
                            text: modelData
                            color: Appearance.colors.colOnSurfaceVariant
                            font.family: Typography.labelSmall.family
                            font.pixelSize: Typography.labelSmall.pixelSize
                        }
                    }
                }
            }

            // 圆角刻度。
            Text {
                text: "形状"
                color: Appearance.colors.colOnSurface
                font.family: Typography.titleMedium.family
                font.pixelSize: Typography.titleMedium.pixelSize
            }
            RowLayout {
                spacing: 12
                Repeater {
                    model: [
                        { label: "extraSmall", radius: Appearance.rounding.extraSmall },
                        { label: "small", radius: Appearance.rounding.small },
                        { label: "group", radius: Appearance.rounding.group },
                        { label: "large", radius: Appearance.rounding.large },
                        { label: "extraLarge", radius: Appearance.rounding.extraLarge }
                    ]
                    delegate: ColumnLayout {
                        spacing: 4
                        Rectangle {
                            Layout.preferredWidth: 96
                            Layout.preferredHeight: 64
                            radius: modelData.radius
                            color: Appearance.colors.colPrimaryContainer
                        }
                        Text {
                            text: modelData.label + "（" + modelData.radius + "）"
                            color: Appearance.colors.colOnSurfaceVariant
                            font.family: Typography.labelSmall.family
                            font.pixelSize: Typography.labelSmall.pixelSize
                        }
                    }
                }
            }
        }

        // StateLayer 预览：真实的 MD3E.Components StateLayer。可直接用鼠标
        // 悬停、按下、点击选中，也可由右侧开关强制状态。
        ColumnLayout {
            visible: root.pageId === "StateLayer"
            width: parent.width
            spacing: 16

            Text {
                text: "StateLayer 状态层"
                color: Appearance.colors.colOnSurface
                font.family: Typography.headlineSmall.family
                font.pixelSize: Typography.headlineSmall.pixelSize
            }
            Text {
                text: "带悬停 / 聚焦 / 按下 / 选中标记的交互式状态叠加层。可直接在下方色块上交互，或使用右侧开关。"
                color: Appearance.colors.colOnSurfaceVariant
                font.family: Typography.bodyMedium.family
                font.pixelSize: Typography.bodyMedium.pixelSize
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }

            RowLayout {
                spacing: 24
                Repeater {
                    model: [
                        { label: "表面", radius: Appearance.rounding.large,
                          base: Appearance.colors.colSurfaceContainerHigh },
                        { label: "主色", radius: Appearance.rounding.full,
                          base: Appearance.colors.colPrimary },
                        { label: "直角", radius: 0,
                          base: Appearance.colors.colSurfaceContainerHighest }
                    ]
                    delegate: ColumnLayout {
                        id: swatch
                        property bool localHovered: false
                        property bool localPressed: false
                        property bool localFocused: false
                        property bool localSelected: false
                        spacing: 8
                        Rectangle {
                            Layout.preferredWidth: 220
                            Layout.preferredHeight: 96
                            radius: modelData.radius
                            color: modelData.base
                            opacity: root.previewDisabled ? 0.4 : 1
                            StateLayer {
                                anchors.fill: parent
                                layerRadius: modelData.radius
                                enabled: !root.previewDisabled
                                hovered: root.previewHovered || swatch.localHovered
                                focused: root.previewFocused || swatch.localFocused
                                pressed: root.previewPressed || swatch.localPressed
                                selected: root.previewSelected || swatch.localSelected
                                selectedEnabled: root.previewSelectedEnabled || swatch.localSelected
                                color: modelData.label === "主色"
                                    ? Appearance.colors.colOnPrimary
                                    : Appearance.colors.colOnSurface
                            }
                            Text {
                                anchors.centerIn: parent
                                text: modelData.label
                                color: modelData.label === "主色"
                                    ? Appearance.colors.colOnPrimary
                                    : Appearance.colors.colOnSurface
                                font.family: Typography.labelLarge.family
                                font.pixelSize: Typography.labelLarge.pixelSize
                            }
                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                focus: true
                                enabled: !root.previewDisabled
                                onEntered: swatch.localHovered = true
                                onExited: {
                                    swatch.localHovered = false;
                                    swatch.localPressed = false;
                                }
                                onPressed: swatch.localPressed = true
                                onReleased: swatch.localPressed = false
                                onActiveFocusChanged: swatch.localFocused = activeFocus
                                onClicked: {
                                    swatch.localSelected = !swatch.localSelected;
                                    forceActiveFocus();
                                }
                                Keys.onPressed: {
                                    if (event.key === Qt.Key_Space || event.key === Qt.Key_Return) {
                                        swatch.localSelected = !swatch.localSelected;
                                        event.accepted = true;
                                    }
                                }
                            }
                        }
                        Text {
                            text: "悬停=" + swatch.localHovered + " 按下=" + swatch.localPressed
                                + " 聚焦=" + swatch.localFocused + " 选中=" + swatch.localSelected
                            color: Appearance.colors.colOnSurfaceVariant
                            font.family: Typography.labelSmall.family
                            font.pixelSize: Typography.labelSmall.pixelSize
                        }
                    }
                }
            }

            Text {
                text: "激活状态：" + (root.previewHovered || root.previewFocused || root.previewPressed
                    || root.previewSelected)
                    .toString()
                color: Appearance.colors.colOnSurfaceVariant
                font.family: Typography.bodySmall.family
                font.pixelSize: Typography.bodySmall.pixelSize
            }
        }

        // Button 预览：使用实时主题令牌渲染真实的 MD3E.Components Button。
        // 变体、尺寸、图标与启用状态来自右侧面板。
        ColumnLayout {
            visible: root.pageId === "Button"
            width: parent.width
            spacing: 20

            property int clickCount: 0

            Text {
                text: "Button 按钮"
                color: Appearance.colors.colOnSurface
                font.family: Typography.headlineSmall.family
                font.pixelSize: Typography.headlineSmall.pixelSize
            }
            Text {
                text: "filled、tonal、outlined 与 text 四种变体，四种尺寸；text 为纯文本变体（不显示图标）；按下时药丸形向小圆角令牌过渡并产生涟漪。可直接点击预览。"
                color: Appearance.colors.colOnSurfaceVariant
                font.family: Typography.bodyMedium.family
                font.pixelSize: Typography.bodyMedium.pixelSize
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }

            Text {
                text: "当前：" + root.buttonVariant + " / " + root.buttonSize
                    + (root.buttonEnabled ? "" : " / 禁用")
                    + " · 已点击 " + parent.clickCount + " 次"
                color: Appearance.colors.colOnSurfaceVariant
                font.family: Typography.labelSmall.family
                font.pixelSize: Typography.labelSmall.pixelSize
            }
            Rectangle {
                id: buttonStage
                Layout.fillWidth: true
                Layout.preferredHeight: 160
                radius: Appearance.rounding.large
                color: Appearance.colors.colSurfaceContainer

                MD3EComponents.Button {
                    anchors.centerIn: parent
                    text: "按钮"
                    iconName: root.buttonIcon
                    variant: root.buttonVariant
                    size: root.buttonSize
                    enabled: root.buttonEnabled
                    onClicked: buttonStage.parent.clickCount += 1
                }
            }

            Text {
                text: "所有尺寸 · 当前变体（点击可切换）"
                color: Appearance.colors.colOnSurface
                font.family: Typography.titleMedium.family
                font.pixelSize: Typography.titleMedium.pixelSize
            }
            Flow {
                Layout.fillWidth: true
                spacing: 16
                Repeater {
                    model: ["small", "medium", "large", "extraLarge"]
                    delegate: ColumnLayout {
                        spacing: 6
                        MD3EComponents.Button {
                            text: modelData
                            iconName: root.buttonIcon
                            variant: root.buttonVariant
                            size: modelData
                            enabled: root.buttonEnabled
                            onClicked: root.buttonSize = modelData
                        }
                        Text {
                            text: modelData
                            color: Appearance.colors.colOnSurfaceVariant
                            font.family: Typography.labelSmall.family
                            font.pixelSize: Typography.labelSmall.pixelSize
                        }
                    }
                }
            }

            Text {
                text: "所有变体 · 当前尺寸（点击可切换）"
                color: Appearance.colors.colOnSurface
                font.family: Typography.titleMedium.family
                font.pixelSize: Typography.titleMedium.pixelSize
            }
            Flow {
                Layout.fillWidth: true
                spacing: 16
                Repeater {
                    model: ["filled", "tonal", "outlined", "text"]
                    delegate: MD3EComponents.Button {
                        text: modelData
                        iconName: "arrow_forward"
                        variant: modelData
                        size: root.buttonSize
                        enabled: root.buttonEnabled
                        onClicked: root.buttonVariant = modelData
                    }
                }
            }

            Text {
                text: "text 变体 · 纯文本按钮（点击可切换为 text 变体）"
                color: Appearance.colors.colOnSurface
                font.family: Typography.titleMedium.family
                font.pixelSize: Typography.titleMedium.pixelSize
            }
            Flow {
                Layout.fillWidth: true
                spacing: 16
                Repeater {
                    model: ["small", "medium", "large", "extraLarge"]
                    delegate: ColumnLayout {
                        spacing: 6
                        MD3EComponents.Button {
                            text: "纯文本"
                            variant: "text"
                            size: modelData
                            enabled: root.buttonEnabled
                            onClicked: root.buttonVariant = "text"
                        }
                        Text {
                            text: modelData
                            color: Appearance.colors.colOnSurfaceVariant
                            font.family: Typography.labelSmall.family
                            font.pixelSize: Typography.labelSmall.pixelSize
                        }
                    }
                }
            }
        }

        // IconButton 预览：真实的 MD3E.Components IconButton，支持四种变体、
        // 圆形/方形外形与四档尺寸，点击直接切换选中状态。
        ColumnLayout {
            visible: root.pageId === "IconButton"
            width: parent.width
            spacing: 20

            Text {
                text: "IconButton 图标按钮"
                color: Appearance.colors.colOnSurface
                font.family: Typography.headlineSmall.family
                font.pixelSize: Typography.headlineSmall.pixelSize
            }
            Text {
                text: "filled、tonal、outlined、standard 四种变体，圆形与方形外形，四档尺寸；点击可切换选中状态。"
                color: Appearance.colors.colOnSurfaceVariant
                font.family: Typography.bodyMedium.family
                font.pixelSize: Typography.bodyMedium.pixelSize
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }
            Text {
                text: "当前：" + root.iconButtonVariant + " / " + root.iconButtonShape
                    + " / " + root.iconButtonSize
                    + (root.iconButtonSelected ? " / 选中" : " / 未选中")
                    + (root.iconButtonEnabled ? "" : " / 禁用")
                color: Appearance.colors.colOnSurfaceVariant
                font.family: Typography.labelSmall.family
                font.pixelSize: Typography.labelSmall.pixelSize
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 120
                radius: Appearance.rounding.large
                color: Appearance.colors.colSurfaceContainer

                MD3EComponents.IconButton {
                    anchors.centerIn: parent
                    iconName: root.iconButtonIcon
                    selectedIconName: "check"
                    variant: root.iconButtonVariant
                    shape: root.iconButtonShape
                    size: root.iconButtonSize
                    selected: root.iconButtonSelected
                    enabled: root.iconButtonEnabled
                    onSelectedChanged: root.iconButtonSelected = selected
                }
            }
            Text {
                text: "所有变体（点击可切换，选中状态同步）"
                color: Appearance.colors.colOnSurface
                font.family: Typography.titleMedium.family
                font.pixelSize: Typography.titleMedium.pixelSize
            }
            Flow {
                Layout.fillWidth: true
                spacing: 16
                Repeater {
                    model: ["filled", "tonal", "outlined", "standard"]
                    delegate: ColumnLayout {
                        spacing: 6
                        MD3EComponents.IconButton {
                            iconName: root.iconButtonIcon
                            selectedIconName: "check"
                            variant: modelData
                            shape: root.iconButtonShape
                            size: root.iconButtonSize
                            selected: root.iconButtonSelected
                            enabled: root.iconButtonEnabled
                            onSelectedChanged: {
                                root.iconButtonSelected = selected;
                                root.iconButtonVariant = modelData;
                            }
                        }
                        Text {
                            text: modelData
                            color: Appearance.colors.colOnSurfaceVariant
                            font.family: Typography.labelSmall.family
                            font.pixelSize: Typography.labelSmall.pixelSize
                        }
                    }
                }
            }
            Text {
                text: "所有尺寸（点击可切换）"
                color: Appearance.colors.colOnSurface
                font.family: Typography.titleMedium.family
                font.pixelSize: Typography.titleMedium.pixelSize
            }
            Flow {
                Layout.fillWidth: true
                spacing: 16
                Repeater {
                    model: ["small", "medium", "large", "extraLarge"]
                    delegate: ColumnLayout {
                        spacing: 6
                        MD3EComponents.IconButton {
                            iconName: root.iconButtonIcon
                            selectedIconName: "check"
                            variant: root.iconButtonVariant
                            shape: root.iconButtonShape
                            size: modelData
                            selected: root.iconButtonSelected
                            enabled: root.iconButtonEnabled
                            onSelectedChanged: {
                                root.iconButtonSelected = selected;
                                root.iconButtonSize = modelData;
                            }
                        }
                        Text {
                            text: modelData
                            color: Appearance.colors.colOnSurfaceVariant
                            font.family: Typography.labelSmall.family
                            font.pixelSize: Typography.labelSmall.pixelSize
                        }
                    }
                }
            }
        }
    }
}
