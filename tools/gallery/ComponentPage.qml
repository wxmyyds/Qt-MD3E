import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components
import MD3E.Components as MD3EComponents

// 显示当前选中组件的预览。每个条目都直接渲染真实的组件库组件，
// 没有仅供预览的实现。组件可直接在预览区交互。
ScrollView {
    id: root
    clip: true
    contentWidth: availableWidth
    onPageIdChanged: contentItem.contentY = 0

    property string pageId: "tokens"
    property bool previewHovered: false
    property bool previewFocused: false
    property bool previewPressed: false
    property bool previewSelected: false
    property bool previewSelectedEnabled: false
    property bool previewDisabled: false

    readonly property QtObject button: QtObject {
        property string variant: "filled"
        property string size: "small"
        property string shape: "round"
        property bool withIcon: false
        property bool enabled: true
        property bool toggle: false
        onVariantChanged: if (variant === "text") toggle = false
        onToggleChanged: if (!toggle) currentButton.checked = false
    }
    readonly property QtObject iconButton: QtObject {
        property string variant: "filled"
        property string size: "small"
        property string shape: "round"
        property string widthMode: "default"
        property bool enabled: true
        property bool toggle: false
        readonly property var actions: [
            { icon: "favorite", label: "收藏" },
            { icon: "bookmark", label: "书签" },
            { icon: "notifications", label: "通知" }
        ]
        property int actionIndex: 0
        readonly property var action: actions[actionIndex]
        onToggleChanged: if (!toggle) currentIconButton.checked = false
        onActionIndexChanged: currentIconButton.checked = false
    }

    Column {
        width: root.availableWidth

        ColumnLayout {
            visible: root.pageId === "tokens"
            width: parent.width
            spacing: 16

            Text {
                text: "MD3E 设计令牌"
                color: Theme.colors.onSurface
                font.family: Typography.headlineSmall.family
                font.pixelSize: Typography.headlineSmall.pixelSize
            }

            // 实时调色板语义角色。
            Flow {
                Layout.fillWidth: true
                spacing: 8

                Repeater {
                    model: Theme.colors.roleNames

                    delegate: ColumnLayout {
                        spacing: 4
                        Rectangle {
                            objectName: "role-" + modelData
                            Layout.preferredWidth: 120
                            Layout.preferredHeight: 56
                            radius: Appearance.rounding.normal
                            color: Theme.colors[modelData]
                            border.width: 0
                        }
                        Text {
                            text: modelData
                            color: Theme.colors.onSurfaceVariant
                            font.family: Typography.labelSmall.family
                            font.pixelSize: Typography.labelSmall.pixelSize
                        }
                    }
                }
            }

            // 圆角刻度。
            Text {
                text: "形状"
                color: Theme.colors.onSurface
                font.family: Typography.titleMedium.family
                font.pixelSize: Typography.titleMedium.pixelSize
            }
            Flow {
                Layout.fillWidth: true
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
                            color: Theme.colors.primaryContainer
                        }
                        Text {
                            text: modelData.label + "（" + modelData.radius + "）"
                            color: Theme.colors.onSurfaceVariant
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
                color: Theme.colors.onSurface
                font.family: Typography.headlineSmall.family
                font.pixelSize: Typography.headlineSmall.pixelSize
            }
            Text {
                text: "带悬停 / 聚焦 / 按下 / 选中标记的交互式状态叠加层。可直接在下方色块上交互，或使用右侧开关。"
                color: Theme.colors.onSurfaceVariant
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
                          base: Theme.colors.surfaceContainerHigh },
                        { label: "主色", radius: Appearance.rounding.full,
                          base: Theme.colors.primary },
                        { label: "直角", radius: 0,
                          base: Theme.colors.surfaceContainerHighest }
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
                                    ? Theme.colors.onPrimary
                                    : Theme.colors.onSurface
                            }
                            Text {
                                anchors.centerIn: parent
                                text: modelData.label
                                color: modelData.label === "主色"
                                    ? Theme.colors.onPrimary
                                    : Theme.colors.onSurface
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
                            color: Theme.colors.onSurfaceVariant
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
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodySmall.family
                font.pixelSize: Typography.bodySmall.pixelSize
            }
        }

        ColumnLayout {
            visible: root.pageId === "Button"
            width: parent.width
            spacing: 16

            Text {
                text: "Button 按钮"
                color: Theme.colors.onSurface
                font.family: Typography.headlineSmall.family
                font.pixelSize: Typography.headlineSmall.pixelSize
            }
            Text {
                text: "当前组件 · " + root.button.variant + " / " + root.button.size + " / " + root.button.shape
                    + (root.button.toggle ? (currentButton.checked ? " / 已选中" : " / 未选中") : " / 普通")
                    + (root.button.enabled ? "" : " / 禁用") + " · 已点击 " + currentButton.clickCount + " 次"
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                color: Theme.colors.onSurface
                font.family: Typography.titleMedium.family
                font.pixelSize: Typography.titleMedium.pixelSize
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 168
                radius: Appearance.rounding.large
                color: Theme.colors.surfaceContainer
                MD3EComponents.Button {
                    id: currentButton
                    objectName: "currentButton"
                    property int clickCount: 0
                    anchors.centerIn: parent
                    text: root.button.toggle ? (checked ? "已收藏" : "收藏") : "保存"
                    iconName: root.button.withIcon ? (checkable ? "favorite" : "save") : ""
                    variant: root.button.variant
                    size: root.button.size
                    shape: root.button.shape
                    checkable: root.button.toggle
                    enabled: root.button.enabled
                    onClicked: ++clickCount
                }
            }

            Text {
                text: "配色样式（点击切换）"
                color: Theme.colors.onSurface
                font.family: Typography.titleMedium.family
                font.pixelSize: Typography.titleMedium.pixelSize
            }
            Flow {
                Layout.fillWidth: true
                spacing: 12
                Repeater {
                    model: ["elevated", "filled", "tonal", "outlined", "text"]
                    delegate: MD3EComponents.Button {
                        required property var modelData
                        objectName: "variant-" + modelData
                        text: modelData
                        iconName: root.button.withIcon ? "save" : ""
                        variant: modelData
                        shape: root.button.shape
                        onClicked: root.button.variant = modelData
                    }
                }
            }
            Text {
                text: "尺寸（点击切换）"
                color: Theme.colors.onSurface
                font.family: Typography.titleMedium.family
                font.pixelSize: Typography.titleMedium.pixelSize
            }
            Flow {
                Layout.fillWidth: true
                spacing: 12
                Repeater {
                    model: ["extraSmall", "small", "medium", "large", "extraLarge"]
                    delegate: MD3EComponents.Button {
                        required property var modelData
                        required property int index
                        objectName: "size-" + modelData
                        text: ["XS", "S", "M", "L", "XL"][index]
                        iconName: root.button.withIcon ? "save" : ""
                        variant: root.button.variant
                        size: modelData
                        shape: root.button.shape
                        onClicked: root.button.size = modelData
                    }
                }
            }
        }

        ColumnLayout {
            visible: root.pageId === "IconButton"
            width: parent.width
            spacing: 16

            Text {
                text: "IconButton 图标按钮"
                color: Theme.colors.onSurface
                font.family: Typography.headlineSmall.family
                font.pixelSize: Typography.headlineSmall.pixelSize
            }
            Text {
                text: "当前组件 · " + root.iconButton.variant + " / " + root.iconButton.size
                    + " / " + root.iconButton.shape + " / " + root.iconButton.widthMode
                    + (root.iconButton.toggle ? (currentIconButton.checked ? " / 已选中" : " / 未选中") : " / 普通")
                    + (root.iconButton.enabled ? "" : " / 禁用") + " · 已点击 " + currentIconButton.clickCount + " 次"
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                color: Theme.colors.onSurface
                font.family: Typography.titleMedium.family
                font.pixelSize: Typography.titleMedium.pixelSize
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 168
                radius: Appearance.rounding.large
                color: Theme.colors.surfaceContainerLow

                MD3EComponents.IconButton {
                    id: currentIconButton
                    objectName: "currentIconButton"
                    property int clickCount: 0
                    anchors.centerIn: parent
                    text: root.iconButton.action.label
                    iconName: root.iconButton.action.icon
                    variant: root.iconButton.variant
                    size: root.iconButton.size
                    widthMode: root.iconButton.widthMode
                    shape: root.iconButton.shape
                    checkable: root.iconButton.toggle
                    enabled: root.iconButton.enabled
                    onClicked: ++clickCount
                }
            }
            Repeater {
                model: [
                    { key: "variant", title: "配色样式", options: ["filled", "tonal", "outlined", "standard"] },
                    { key: "size", title: "尺寸", options: ["extraSmall", "small", "medium", "large", "extraLarge"] },
                    { key: "widthMode", title: "宽度", options: ["narrow", "default", "wide"] }
                ]
                delegate: ColumnLayout {
                    id: section
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 12

                    Text {
                        text: section.modelData.title + "（点击切换）"
                        color: Theme.colors.onSurface
                        font.family: Typography.titleMedium.family
                        font.pixelSize: Typography.titleMedium.pixelSize
                    }
                    Flow {
                        Layout.fillWidth: true
                        spacing: 16
                        Repeater {
                            model: section.modelData.options
                            delegate: ColumnLayout {
                                id: sample
                                required property string modelData
                                readonly property string key: section.modelData.key
                                spacing: 4
                                MD3EComponents.IconButton {
                                    objectName: "icon-" + sample.key + "-" + sample.modelData
                                    Layout.alignment: Qt.AlignHCenter
                                    text: "切换" + section.modelData.title + "为 " + sample.modelData
                                    iconName: root.iconButton.action.icon
                                    variant: sample.key === "variant" ? sample.modelData : root.iconButton.variant
                                    shape: root.iconButton.shape
                                    size: sample.key === "size" ? sample.modelData : root.iconButton.size
                                    widthMode: sample.key === "widthMode" ? sample.modelData : root.iconButton.widthMode
                                    onClicked: root.iconButton[sample.key] = sample.modelData
                                }
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: sample.modelData
                                    color: Theme.colors.onSurfaceVariant
                                    font.family: Typography.labelSmall.family
                                    font.pixelSize: Typography.labelSmall.pixelSize
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
