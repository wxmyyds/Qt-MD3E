import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as MD3EComponents

Rectangle {
    id: root

    property alias wallpaperSeed: themeControls.wallpaperSeed
    property string currentId: "Button"
    property var pages: [
        { id: "tokens", label: "设计令牌", category: "主题" },
        { id: "StateLayer", label: "StateLayer 状态层", category: "组件" },
        { id: "RippleEffect", label: "RippleEffect 涟漪", category: "组件" },
        { id: "Button", label: "Button 按钮", category: "组件" },
        { id: "IconButton", label: "IconButton 图标按钮", category: "组件" },
        { id: "ButtonGroup", label: "ButtonGroup 按钮组", category: "组件" },
        { id: "SplitButton", label: "SplitButton 分段按钮", category: "组件" },
        { id: "FloatingActionButton", label: "FAB 悬浮操作按钮", category: "组件" },
        { id: "ExtendedFloatingActionButton", label: "Extended FAB 扩展悬浮按钮", category: "组件" },
        { id: "FloatingActionButtonMenu", label: "FAB Menu 悬浮菜单", category: "组件" },
        { id: "Tooltip", label: "Tooltip 提示", category: "组件" },
        { id: "Badge", label: "Badge 徽标", category: "组件" },
        { id: "Menu", label: "Menu 菜单", category: "组件" },
        { id: "Card", label: "Card 卡片", category: "组件" },
        { id: "Carousel", label: "Carousel 轮播", category: "组件" },
        { id: "CheckBox", label: "CheckBox 复选框", category: "组件" },
        { id: "Chip", label: "Chips 标签", category: "组件" },
        { id: "DatePicker", label: "Date pickers 日期选择器", category: "组件" },
        { id: "TimePicker", label: "Time pickers 时间选择器", category: "组件" },
        { id: "Dialog", label: "Dialogs 对话框", category: "组件" },
    ]

    property bool inspectorOpen: true

    function containsItem(item, ancestor) {
        for (let current = item; current; current = current.parent) {
            if (current === ancestor)
                return true;
        }
        return false;
    }

    function revealFocus() {
        const focused = root.Window.window?.activeFocusItem;
        if (!focused || !focused.visible || !focused.enabled)
            return;
        for (const view of [componentPage, inspector]) {
            if (!containsItem(focused, view.contentItem))
                continue;
            const y = focused.mapToItem(view, 0, 0).y;
            const margin = 6;
            const delta = y < margin ? y - margin : Math.max(0, y + focused.height + margin - view.availableHeight);
            const flickable = view.contentItem;
            flickable.contentY = Math.max(0, Math.min(flickable.contentY + delta, view.contentHeight - view.availableHeight));
            return;
        }
    }

    color: Theme.colors.surfaceContainer

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // 左侧：分类与组件列表。
        Item {
            objectName: "componentListSurface"
            Layout.preferredWidth: 220
            Layout.fillHeight: true

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 12

                Text {
                    text: "Qt-MD3E"
                    color: Theme.colors.onSurface
                    font.family: Typography.titleLarge.family
                    font.pixelSize: Typography.titleLarge.pixelSize
                    font.weight: Font.DemiBold
                }
                Text {
                    text: "画廊 · 本地预览"
                    color: Theme.colors.onSurfaceVariant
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
                        required property var modelData
                        width: ListView.view.width
                        text: modelData.label
                        variant: root.currentId === modelData.id ? "filled" : "text"
                        onClicked: root.currentId = modelData.id
                    }
                }

                Text {
                    text: "每个组件验收通过后加入列表。"
                    color: Theme.colors.onSurfaceVariant
                    font.family: Typography.bodySmall.family
                    font.pixelSize: Typography.bodySmall.pixelSize
                    wrapMode: Text.Wrap
                    Layout.fillWidth: true
                }
            }
        }

        // 中间：实际组件 / 页面。
        Item {
            objectName: "componentPreviewSurface"
            Layout.fillWidth: true
            Layout.fillHeight: true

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
                        id: inspectorToggle
                        objectName: "inspectorToggle"
                        text: root.inspectorOpen ? "收起属性面板" : "展开属性面板"
                        variant: root.inspectorOpen ? "tonal" : "text"
                        onClicked: root.inspectorOpen = !root.inspectorOpen
                    }
                }

                ComponentPage {
                    id: componentPage
                    objectName: "componentPage"
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.leftMargin: 24
                    Layout.rightMargin: 24
                    Layout.bottomMargin: 24
                    pageId: root.currentId
                }
            }
        }

        // 右侧：属性与状态控制（可收起）。
        Rectangle {
            Layout.preferredWidth: root.inspectorOpen ? 300 : 0
            Layout.fillHeight: true
            color: Theme.colors.surfaceContainerLow
            clip: true

            Behavior on Layout.preferredWidth {
                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
            }

            ScrollView {
                id: inspector
                objectName: "inspectorPanel"
                width: 300 - 2 * anchors.margins
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.margins: 16
                clip: true
                enabled: root.inspectorOpen
                contentWidth: availableWidth

                ColumnLayout {
                    width: inspector.availableWidth
                    spacing: 16

                    Text {
                        text: "主题"
                        color: Theme.colors.onSurface
                        font.family: Typography.titleMedium.family
                        font.pixelSize: Typography.titleMedium.pixelSize
                        font.weight: Font.DemiBold
                    }
                    ThemeControls {
                        id: themeControls
                        Layout.fillWidth: true
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: Theme.colors.outlineVariant
                    }

                    PropertyPanel {
                        Layout.fillWidth: true
                        pageId: root.currentId
                        stateLayer: componentPage.stateLayer
                        ripple: componentPage.ripple
                        button: componentPage.button
                        iconButton: componentPage.iconButton
                        buttonGroup: componentPage.buttonGroup
                        splitButton: componentPage.splitButton
                        floatingActionButton: componentPage.floatingActionButton
                        extendedFab: componentPage.extendedFab
                        fabMenu: componentPage.fabMenu
                        tooltip: componentPage.tooltip
                        badge: componentPage.badge
                        menu: componentPage.menu
                        card: componentPage.card
                        carousel: componentPage.carousel
                        checkBox: componentPage.checkBox
                        chip: componentPage.chip
                        datePicker: componentPage.datePicker
                        timePicker: componentPage.timePicker
                        dialog: componentPage.dialog
                    }
                }
            }
        }
    }

    Connections {
        target: root.Window.window
        function onActiveFocusItemChanged() {
            Qt.callLater(root.revealFocus);
        }
    }

    onInspectorOpenChanged: {
        if (!inspectorOpen)
            inspectorToggle.forceActiveFocus(Qt.OtherFocusReason);
    }
}
