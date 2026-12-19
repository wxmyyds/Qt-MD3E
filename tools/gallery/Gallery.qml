import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import MD3E.Color
import MD3E.Theme
import MD3E.Components as MD3EComponents

Rectangle {
    id: root

    property string currentId: "Button"
    property var pages: [
        { id: "tokens", label: "设计令牌", category: "主题" },
        { id: "StateLayer", label: "StateLayer 状态层", category: "组件" },
        { id: "Button", label: "Button 按钮", category: "组件" },
        { id: "IconButton", label: "IconButton 图标按钮", category: "组件" },
    ]

    property bool inspectorOpen: true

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

    color: Appearance.colors.colLayer0

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // 左侧：分类与组件列表。
        Rectangle {
            Layout.preferredWidth: 220
            Layout.fillHeight: true
            color: Appearance.colors.colLayer1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                Text {
                    text: "Qt-MD3E"
                    color: Appearance.colors.colOnSurface
                    font.family: Typography.titleLarge.family
                    font.pixelSize: Typography.titleLarge.pixelSize
                    font.weight: Font.DemiBold
                }
                Text {
                    text: "画廊 · 本地预览"
                    color: Appearance.colors.colOnSurfaceVariant
                    font.family: Typography.labelSmall.family
                    font.pixelSize: Typography.labelSmall.pixelSize
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }

                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 2
                    model: root.pages
                    delegate: MD3EComponents.Button {
                        width: ListView.view.width
                        text: modelData.label
                        variant: root.currentId === modelData.id ? "filled" : "text"
                        onClicked: root.currentId = modelData.id
                    }
                }

                Text {
                    text: "每个组件验收通过后加入列表。"
                    color: Appearance.colors.colOnSurfaceVariant
                    font.family: Typography.bodySmall.family
                    font.pixelSize: Typography.bodySmall.pixelSize
                    wrapMode: Text.Wrap
                    Layout.fillWidth: true
                }
            }
        }

        // 中间：实际组件 / 页面。
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: Appearance.colors.colLayer0

            ColumnLayout {
                anchors.fill: parent
                spacing: 0

                // 顶部工具栏：切换右侧属性面板。
                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 44
                    Layout.leftMargin: 24
                    Layout.rightMargin: 16
                    spacing: 8

                    Item { Layout.fillWidth: true }

                    MD3EComponents.Button {
                        text: root.inspectorOpen ? "收起属性面板" : "展开属性面板"
                        variant: root.inspectorOpen ? "tonal" : "text"
                        onClicked: root.inspectorOpen = !root.inspectorOpen
                    }
                }

                ComponentPage {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.leftMargin: 24
                    Layout.rightMargin: 24
                    Layout.bottomMargin: 24
                    pageId: root.currentId
                    previewHovered: root.stateHovered === "true"
                    previewFocused: root.stateFocused === "true"
                    previewPressed: root.statePressed === "true"
                    previewSelected: root.stateSelected === "true"
                    previewSelectedEnabled: root.stateSelectedEnabled === "true"
                    previewDisabled: root.stateDisabled === "true"
                    buttonVariant: root.buttonVariant
                    buttonSize: root.buttonSize
                    buttonContentMode: root.buttonContentMode
                    buttonEnabled: root.buttonEnabled === "true"
                    iconButtonVariant: root.iconButtonVariant
                    iconButtonShape: root.iconButtonShape
                    iconButtonSize: root.iconButtonSize
                    iconButtonIcon: root.iconButtonIcon
                    iconButtonSelected: root.iconButtonSelected === "true"
                    iconButtonEnabled: root.iconButtonEnabled === "true"
                }
            }
        }

        // 右侧：属性与状态控制（可收起）。
        Rectangle {
            Layout.preferredWidth: root.inspectorOpen ? 300 : 0
            Layout.fillHeight: true
            color: Appearance.colors.colLayer1
            clip: true

            Behavior on Layout.preferredWidth {
                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
            }

            ScrollView {
                width: 300
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.margins: 16
                clip: true
                contentWidth: availableWidth

                ColumnLayout {
                    width: parent.width
                    spacing: 16

                    Text {
                        text: "主题"
                        color: Appearance.colors.colOnSurface
                        font.family: Typography.titleMedium.family
                        font.pixelSize: Typography.titleMedium.pixelSize
                        font.weight: Font.DemiBold
                    }
                    ThemeControls {
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: Appearance.colors.colOutlineVariant
                    }

                    PropertyPanel {
                        Layout.fillWidth: true
                        pageId: root.currentId
                        stateHovered: root.stateHovered
                        stateFocused: root.stateFocused
                        statePressed: root.statePressed
                        stateSelected: root.stateSelected
                        stateSelectedEnabled: root.stateSelectedEnabled
                        stateDisabled: root.stateDisabled
                        onStateHoveredChanged: root.stateHovered = stateHovered
                        onStateFocusedChanged: root.stateFocused = stateFocused
                        onStatePressedChanged: root.statePressed = statePressed
                        onStateSelectedChanged: root.stateSelected = stateSelected
                        onStateSelectedEnabledChanged: root.stateSelectedEnabled = stateSelectedEnabled
                        onStateDisabledChanged: root.stateDisabled = stateDisabled
                        buttonVariant: root.buttonVariant
                        buttonSize: root.buttonSize
                        buttonContentMode: root.buttonContentMode
                        buttonEnabled: root.buttonEnabled
                        onButtonVariantChanged: root.buttonVariant = buttonVariant
                        onButtonSizeChanged: root.buttonSize = buttonSize
                        onButtonContentModeChanged: root.buttonContentMode = buttonContentMode
                        onButtonEnabledChanged: root.buttonEnabled = buttonEnabled
                        iconButtonVariant: root.iconButtonVariant
                        iconButtonShape: root.iconButtonShape
                        iconButtonSize: root.iconButtonSize
                        iconButtonIcon: root.iconButtonIcon
                        iconButtonSelected: root.iconButtonSelected
                        iconButtonEnabled: root.iconButtonEnabled
                        onIconButtonVariantChanged: root.iconButtonVariant = iconButtonVariant
                        onIconButtonShapeChanged: root.iconButtonShape = iconButtonShape
                        onIconButtonSizeChanged: root.iconButtonSize = iconButtonSize
                        onIconButtonIconChanged: root.iconButtonIcon = iconButtonIcon
                        onIconButtonSelectedChanged: root.iconButtonSelected = iconButtonSelected
                        onIconButtonEnabledChanged: root.iconButtonEnabled = iconButtonEnabled
                    }
                }
            }
        }
    }
}
