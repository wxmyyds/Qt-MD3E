import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import MD3E.Theme

Rectangle {
    id: root

    property alias wallpaperSeed: themeControls.wallpaperSeed
    property string currentId: "Button"
    readonly property var pages: [
        { id: "tokens", name: "MD3E", label: "设计令牌" },
        { id: "StateLayer", name: "State layers", label: "状态层" },
        { id: "RippleEffect", name: "Ripple", label: "涟漪" },
        { id: "Button", name: "Buttons", label: "按钮" },
        { id: "IconButton", name: "Icon buttons", label: "图标按钮" },
        { id: "ButtonGroup", name: "Button groups", label: "按钮组" },
        { id: "SplitButton", name: "Split buttons", label: "拆分按钮" },
        { id: "FloatingActionButton", name: "FABs", label: "悬浮操作按钮" },
        { id: "ExtendedFloatingActionButton", name: "Extended FABs", label: "扩展悬浮操作按钮" },
        { id: "FloatingActionButtonMenu", name: "FAB menu", label: "悬浮操作按钮菜单" },
        { id: "Tooltip", name: "Tooltips", label: "工具提示" },
        { id: "Badge", name: "Badges", label: "徽标" },
        { id: "Menu", name: "Menus", label: "菜单" },
        { id: "Card", name: "Cards", label: "卡片" },
        { id: "Carousel", name: "Carousel", label: "轮播" },
        { id: "Checkbox", name: "Checkbox", label: "复选框" },
        { id: "RadioButton", name: "Radio buttons", label: "单选按钮" },
        { id: "Switch", name: "Switches", label: "开关" },
        { id: "ScrollField", name: "Scroll fields", label: "滚轮字段" },
        { id: "Chip", name: "Chips", label: "标签" },
        { id: "DatePicker", name: "Date pickers", label: "日期选择器" },
        { id: "TimePicker", name: "Time pickers", label: "时间选择器" },
        { id: "Dialog", name: "Dialogs", label: "对话框" },
        { id: "Divider", name: "Divider", label: "分隔线" },
        { id: "List", name: "Lists", label: "列表" },
        { id: "LoadingIndicator", name: "Loading indicator", label: "加载指示器" },
        { id: "ProgressIndicator", name: "Progress indicators", label: "进度指示器" },
        { id: "NavigationBar", name: "Navigation bar", label: "导航栏" },
        { id: "NavigationRail", name: "Navigation rail", label: "导航轨" },
        { id: "Tabs", name: "Tabs", label: "选项卡" },
        { id: "TextField", name: "Text fields", label: "文本框" },
        { id: "Toolbar", name: "Toolbars", label: "工具栏" },
        { id: "Search", name: "Search", label: "搜索" },
        { id: "AppBar", name: "App bars", label: "应用栏" },
        { id: "BottomSheet", name: "Bottom sheets", label: "底部面板" },
        { id: "SideSheet", name: "Side sheets", label: "侧边面板" },
        { id: "Slider", name: "Sliders", label: "滑块" },
        { id: "Snackbar", name: "Snackbars", label: "消息条" }
    ]
    readonly property var currentPage: pages.find(page => page.id === currentId)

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
                    id: navigation
                    objectName: "componentList"
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 2
                    model: root.pages
                    delegate: PanelOption {
                        required property var modelData
                        required property int index
                        width: navigation.width
                        focusPolicy: activeFocus || ListView.isCurrentItem ? Qt.StrongFocus : Qt.ClickFocus
                        // Virtualized delegates need not be in model order in the focus chain.
                        Keys.onPressed: event => {
                            const tab = event.key === Qt.Key_Tab;
                            if (!tab && event.key !== Qt.Key_Backtab && event.key !== Qt.Key_Up && event.key !== Qt.Key_Down) return;
                            const forward = tab ? !(event.modifiers & Qt.ShiftModifier) : event.key === Qt.Key_Down;
                            const next = index + (forward ? 1 : -1);
                            if (next < 0 || next >= navigation.count) return;
                            event.accepted = true;
                            navigation.positionViewAtIndex(next, ListView.Contain);
                            navigation.itemAtIndex(next).forceActiveFocus(forward ? Qt.TabFocusReason : Qt.BacktabFocusReason);
                        }
                        onActiveFocusChanged: {
                            if (!activeFocus) return;
                            navigation.currentIndex = index;
                            navigation.positionViewAtIndex(index, ListView.Contain);
                        }
                        text: modelData.label
                        checked: root.currentId === modelData.id
                        onClick: () => root.currentId = modelData.id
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

                    PanelOption {
                        id: inspectorToggle
                        objectName: "inspectorToggle"
                        text: root.inspectorOpen ? "收起属性面板" : "展开属性面板"
                        checked: root.inspectorOpen
                        onClick: () => root.inspectorOpen = !root.inspectorOpen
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
                    pages: root.pages
                    onPageRequested: id => root.currentId = id
                    pageTitle: root.currentPage.name + " " + root.currentPage.label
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
                        pageLabel: root.currentPage.label
                        optionLabels: componentPage.optionLabels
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
                        radioButton: componentPage.radioButton
                        switchSettings: componentPage.switchSettings
                        scrollField: componentPage.scrollField
                        chip: componentPage.chip
                        datePicker: componentPage.datePicker
                        timePicker: componentPage.timePicker
                        dialog: componentPage.dialog
                        divider: componentPage.divider
                        listSettings: componentPage.listSettings
                        loadingIndicator: componentPage.loadingIndicator
                        progressIndicator: componentPage.progressIndicator
                        navigationBar: componentPage.navigationBar
                        navigationRail: componentPage.navigationRail
                        tabs: componentPage.tabs
                        textField: componentPage.textField
                        toolbar: componentPage.toolbar
                        search: componentPage.search
                        appBar: componentPage.appBar
                        bottomSheet: componentPage.bottomSheet
                        sideSheet: componentPage.sideSheet
                        slider: componentPage.slider
                        snackbar: componentPage.snackbar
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
