import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Templates as T
import MD3E.Theme
import MD3E.Icons
import MD3E.Components as MD3EComponents

// 显示当前选中组件的预览。每个条目都直接渲染真实的组件库组件，
// 没有仅供预览的实现。组件可直接在预览区交互。
ScrollView {
    id: root
    clip: true
    contentWidth: availableWidth
    onPageIdChanged: contentItem.contentY = 0

    property string pageId: "tokens"
    required property string pageTitle
    property var pages: []
    signal pageRequested(string id)
    readonly property var optionLabels: ({
        filled: "填充", elevated: "抬升", tonal: "色调", outlined: "描边", text: "文字", standard: "标准", vibrant: "鲜明",
        baseline: "基础", extraSmall: "超小", small: "小", medium: "中", large: "大", extraLarge: "超大", fab: "标准",
        round: "圆形", square: "方形", narrow: "窄", uniform: "等宽", default: "默认", wide: "宽",
        independent: "独立", single: "单选", multiple: "多选",
        primary: "主色", secondary: "次色", tertiary: "第三色",
        primaryContainer: "主色容器", secondaryContainer: "次色容器", tertiaryContainer: "第三色容器"
    })
    readonly property color previewColor: Theme.colors.surfaceBright
    readonly property QtObject stateLayer: QtObject {
        property bool hovered: false
        property bool focused: false
        property bool pressed: false
        property bool dragged: false
        property bool disabled: false
    }

    readonly property QtObject ripple: QtObject {
        property bool bounded: true
        property bool enabled: true
        property bool round: false
        property bool slow: false
        readonly property int speedFactor: slow ? 4 : 1
    }

    readonly property QtObject button: QtObject {
        property string variant: "filled"
        property string size: "small"
        property string shape: "round"
        property bool withIcon: false
        property bool enabled: true
        property bool toggle: false
        onVariantChanged: if (variant === "text") toggle = false
    }
    readonly property QtObject iconButton: QtObject {
        property string variant: "filled"
        property string size: "small"
        property string shape: "round"
        property string widthOption: "uniform"
        property bool enabled: true
        property bool toggle: false
        readonly property var actions: [
            { icon: "favorite", label: "收藏" },
            { icon: "bookmark", label: "书签" },
            { icon: "notifications", label: "通知" }
        ]
        property int actionIndex: 0
        readonly property var action: actions[actionIndex]
    }

    readonly property QtObject buttonGroup: QtObject {
        property string size: "medium"
        property string shape: "round"
        property string selectionMode: "default"
        property bool selectionRequired: false
        property bool mirrored: false
        property bool enabled: true
    }

    readonly property QtObject splitButton: QtObject {
        property string size: "small"
        property string variant: "filled"
        property string content: "both"
        property string menuVariant: "standard"
        property string selectionMode: "action"
        property bool enabled: true
        property bool rtl: false
        property int clicks: 0
        property string result: "点击主按钮发送，或打开菜单选择其他操作"
        readonly property var items: selectionMode === "action" ? [
            { text: "定时发送", iconName: "schedule" }, { text: "保存草稿", iconName: "draft" }
        ] : selectionMode === "single" ? [
            { text: "立即发送", selected: true }, { text: "明早发送" }, { text: "下周发送" }
        ] : [{ text: "请求回执" }, { text: "发送副本给自己" }]
        onSelectionModeChanged: result = "请选择发送选项"
    }

    component FabSettings: QtObject {
        property string size: "medium"
        property string variant: "primaryContainer"
        property bool enabled: true
    }

    readonly property FabSettings floatingActionButton: FabSettings {}
    readonly property FabSettings extendedFab: FabSettings {
        property bool withIcon: true
        property bool expanded: true
        property bool rtl: false
    }

    readonly property FabSettings fabMenu: FabSettings {
        property bool rtl: false
        property bool disableSecond: false
        property int count: 3
        property string result: "尚未选择"
        readonly property var actions: [
            {text: "文档", iconName: "description"},
            {text: "电子表格", iconName: "table_chart", enabled: !disableSecond},
            {text: "演示文稿", iconName: "slideshow"},
            {text: "文件夹", iconName: "create_new_folder"},
            {text: "绘图", iconName: "draw"},
            {text: "表单", iconName: "list_alt"}
        ]
    }

    readonly property QtObject tooltip: QtObject {
        property bool showHeadline: true
        property int actions: 2
        property string result: "尚未选择操作"
    }

    readonly property QtObject badge: QtObject {
        property bool shown: true
        property bool rtl: false
        property var value: 12
    }

    readonly property QtObject datePicker: QtObject {
        property string variant: "docked"
        property bool range: false
        property bool bounded: false
        property bool english: false
        property bool rtl: false
        property bool enabled: true
    }
    readonly property QtObject timePicker: QtObject {
        property string variant: "scroll"
        property bool modal: false
        property string hourCycle: "auto"
        property bool english: false
        property bool rtl: false
        property bool enabled: true
    }
    readonly property QtObject navigationBar: QtObject {
        property string itemOrientation: "vertical"
        property string arrangement: "auto"
        property int destinationCount: 4
        property real textScale: 1.0
        property bool showBadges: true
        property bool showFab: false
        property bool disableThird: false
        property bool enabled: true
        property bool rtl: false
        onItemOrientationChanged: {
            if (itemOrientation === "vertical" && destinationCount > 5)
                destinationCount = 5;
        }
    }
    readonly property QtObject navigationRail: QtObject {
        readonly property bool expanded: railExample.expanded
        property bool modal: false
        property bool hideOnCollapse: false
        property bool narrow: false
        property bool centered: false
        property bool showMenu: true
        property bool dividerVisible: false
        property bool fullWidthIndicator: false
        property bool showFab: true
        property bool showBadges: true
        property bool showSecondary: true
        property bool rtl: false
        property real textScale: 1.0

        function toggle() { railExample.toggle() }
    }
    readonly property QtObject tabs: QtObject {
        property bool showBadge: true
        property bool disableSecond: false
        property bool enabled: true
        property bool rtl: false
        signal jumpToEdge(bool last)
    }
    readonly property QtObject textField: QtObject {
        property bool showAffixes: true
        property bool isError: false
        property bool readOnly: false
        property bool enabled: true
        property bool rtl: false
    }
    readonly property QtObject toolbar: QtObject {
        property string variant: "standard"
        property string direction: "horizontal"
        property bool expanded: true
        property bool showFab: true
        property bool enabled: true
        property string scrollMode: "static"
        readonly property bool floating: direction !== "docked"
        onFloatingChanged: if (!floating && scrollMode === "collapse") scrollMode = "static"
    }
    readonly property QtObject appBar: QtObject {
        property string variant: "medium"
        readonly property bool withSearch: variant === "search"
        property int searchAlignment: Qt.AlignHCenter
        property bool adaptiveWidth: false
        property bool centered: false
        property bool subtitle: false
        property bool rtl: false
        property string scrollMode: "exitUntilCollapsed"
    }
    readonly property QtObject sideSheet: QtObject {
        property string variant: "auto"
        property bool detached: false
        property bool rtl: false
        property bool withBack: true
        property bool longContent: false
        property bool showDivider: true
        property int sheetWidth: 256
    }
    readonly property QtObject snackbar: QtObject {
        property string action: "undo"
        property bool twoLines: false
        property bool withDismissAction: true
        property bool rtl: false
        readonly property bool busy: snackbarLoader.item?.pendingCount > 0
    }
    readonly property QtObject slider: QtObject {
        property string size: "extraSmall"
        property bool discrete: false
        property bool showValueIndicator: true
        property bool showStopIndicator: true
        property bool insetIcon: false
        property bool enabled: true
        property bool rtl: false
    }
    readonly property QtObject bottomSheet: QtObject {
        property string variant: "standard"
        property bool longContent: false
        property bool withHandle: true
        property bool gesturesEnabled: true
        property bool rtl: false
    }
    readonly property QtObject search: QtObject {
        property string layout: "auto"
        property bool enabled: true
        property bool rtl: false
    }
    readonly property QtObject progressIndicator: QtObject {
        property string variant: "linear"
        property bool wavy: false
        property bool indeterminate: false
        property real progress: 0.65
        property bool thick: false
        property int sizeIndex: 1
        property bool trackVisible: true
        property bool stopIndicatorVisible: true
        property bool running: true
        property bool delayed: false
        property bool rtl: false
    }
    readonly property QtObject loadingIndicator: QtObject {
        property bool contained: false
        property bool determinate: false
        property real progress: 0.65
        property bool running: true
        property bool delayed: false
        property int delayMs: 200
        property int sizeIndex: 1
        property bool rtl: false
    }
    readonly property QtObject listSettings: QtObject {
        property string variant: "segmented"
        property string selectionMode: "singleAction"
        property bool expandable: true
        property bool dividers: false
        property bool disabled: false
        property bool dragged: false
        property bool rtl: false
        property bool longList: false
    }
    readonly property QtObject divider: QtObject {
        property bool vertical: false
        property bool startInset: false
        property bool endInset: false
        property bool thick: false
        property bool accent: false
        property bool rtl: false
    }
    readonly property QtObject dialog: QtObject {
        property string variant: "basic"
        property bool alert: false
        property bool withIcon: false
        property bool confirmOnly: false
        property bool longContent: false
        property bool longActions: false
        property bool dismissOnClickOutside: true
        property bool confirmEnabled: true
        property bool rtl: false
        onConfirmEnabledChanged: if (!confirmEnabled) confirmOnly = false
    }
    readonly property QtObject chip: QtObject {
        property string variant: "filter"
        property string trailingAction: "menu"
        property bool compactMenu: false
        property bool elevated: false
        property bool avatar: true
        property bool withIcon: true
        property bool showCheckmark: true
        property bool checked: false
        property bool enabled: true
        property bool dragged: false
        property bool rtl: false
        property bool single: false
    }

    readonly property QtObject scrollField: QtObject {
        property bool enabled: true
        property bool compact: false
        property bool rtl: false
    }

    readonly property QtObject switchSettings: QtObject {
        property bool checked: true
        property bool sound: true
        property bool vibrate: false
        property bool enabled: true
        property bool rtl: false
    }

    readonly property QtObject radioButton: QtObject {
        property int choice: 0
        property bool enabled: true
        property bool disableSecond: false
        property bool rtl: false
    }

    readonly property QtObject checkBox: QtObject {
        property int checkState: Qt.Unchecked
        property bool showLabel: true
        property bool error: false
        property bool enabled: true
        property bool rtl: false
    }

    readonly property QtObject carousel: QtObject {
        property bool userScrollEnabled: true
        property string layout: "multiBrowse"
        property real preferredItemWidth: Appearance.carousel.preferredItemWidth
        property real itemSpacing: layout === "fullScreen" ? 16 : 8
        property bool outlined: false
        property bool reducedMotion: false
        property bool disableSecond: false
        property bool enabled: true
        property bool rtl: false
        onLayoutChanged: itemSpacing = layout === "fullScreen" ? 16 : 8
    }

    readonly property QtObject card: QtObject {
        property string variant: "filled"
        property bool clickable: false
        property bool dragged: false
        property bool enabled: true
        property bool rtl: false
        property int clicks: 0
        property string result: "尚未操作"
        function activate(source) {
            result = source + " · 查看行程 × " + (++clicks);
        }
    }

    readonly property QtObject menu: QtObject {
        property string variant: "standard"
        property bool rtl: false
        property int exampleIndex: 0
        readonly property var example: examples[exampleIndex]
        readonly property var examples: [
            { key: "action", label: "标准操作", title: "文件操作", mode: "action", items: [
                { text: "预览", iconName: "visibility" },
                { text: "分享", iconName: "share" },
                { text: "复制链接", iconName: "link" },
                { text: "下载", iconName: "download", groupBreak: "divider" },
                { text: "移至回收站", iconName: "delete" }
            ] },
            { key: "grouped", label: "分组操作", title: "编辑操作", mode: "action", items: [
                { text: "撤销", iconName: "undo", trailingText: "Ctrl+Z", groupLabel: "历史记录" },
                { text: "重做", iconName: "redo", trailingText: "Ctrl+Y", enabled: false },
                { text: "剪切", iconName: "content_cut", trailingText: "Ctrl+X", groupBreak: "gap", groupLabel: "编辑" },
                { text: "复制", iconName: "content_copy", trailingText: "Ctrl+C" },
                { text: "粘贴", iconName: "content_paste", trailingText: "Ctrl+V" },
                { text: "更多操作", iconName: "more_horiz", children: [
                    { text: "查看评论", iconName: "comment", badge: 3 },
                    { text: "导出", iconName: "download", children: [
                        { text: "PDF 文档", supportingText: "适合打印" },
                        { text: "PNG 图片", supportingText: "保留透明背景" }
                    ] }
                ] }
            ] },
            { key: "single", label: "单选", title: "排序方式", mode: "single", items: [
                { text: "名称" }, { text: "修改时间", selected: true }, { text: "文件大小" }
            ] },
            { key: "multiple", label: "多选", title: "显示栏目", mode: "multiple", items: [
                { text: "所有者", selected: true }, { text: "修改时间", selected: true },
                { text: "文件类型" }, { text: "文件大小" }
            ] },
            { key: "long", label: "长列表", title: "跳转到页面", mode: "action",
              items: Array.from({ length: 30 }, (_, i) => ({ text: "第 " + (i + 1) + " 页" })) }
        ]
    }

    Column {
        width: root.availableWidth
        spacing: 16

        Text {
            objectName: "pageHeading"
            width: parent.width
            text: root.pageTitle
            wrapMode: Text.Wrap
            color: Theme.colors.onSurface
            font.family: Typography.headlineSmall.family
            font.pixelSize: Typography.headlineSmall.pixelSize
        }

        ColumnLayout {
            visible: root.pageId === "tokens"
            width: parent.width
            spacing: 16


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

        ColumnLayout {
            visible: root.pageId === "StateLayer"
            width: parent.width
            spacing: 16

            Text {
                text: "在色块上悬停、按下或拖动，或用 Tab 聚焦、空格按下。右侧开关可同时模拟多个状态。"
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodyMedium.family
                font.pixelSize: Typography.bodyMedium.pixelSize
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }
            Flow {
                Layout.fillWidth: true
                spacing: 16
                Repeater {
                    model: [
                        { label: "表面", radius: Appearance.rounding.large,
                          base: Theme.colors.surfaceContainerHigh, content: Theme.colors.onSurface },
                        { label: "主色", radius: Appearance.rounding.full,
                          base: Theme.colors.primary, content: Theme.colors.onPrimary },
                        { label: "直角", radius: 0,
                          base: Theme.colors.surfaceContainerHighest, content: Theme.colors.onSurface }
                    ]
                    delegate: ColumnLayout {
                        id: swatch
                        required property var modelData
                        required property int index
                        spacing: 8

                        T.AbstractButton {
                            id: host
                            objectName: "stateHost-" + swatch.index
                            Layout.preferredWidth: 208
                            Layout.preferredHeight: 96
                            enabled: !root.stateLayer.disabled
                            hoverEnabled: true
                            focusPolicy: Qt.StrongFocus
                            text: swatch.modelData.label
                            Accessible.name: text
                            opacity: enabled ? 1 : 0.4

                            background: Rectangle {
                                radius: swatch.modelData.radius
                                color: swatch.modelData.base
                                DragHandler {
                                    id: drag
                                    target: null
                                }
                                MD3EComponents.StateLayer {
                                    id: feedback
                                    objectName: "stateLayer-" + swatch.index
                                    anchors.fill: parent
                                    layerRadius: parent.radius
                                    hovered: host.hovered || root.stateLayer.hovered
                                    focused: host.visualFocus || root.stateLayer.focused
                                    pressed: host.down || root.stateLayer.pressed
                                    dragged: drag.active || root.stateLayer.dragged
                                    color: swatch.modelData.content
                                }
                            }
                            contentItem: Text {
                                text: host.text
                                color: swatch.modelData.content
                                font.family: Typography.labelLarge.family
                                font.pixelSize: Typography.labelLarge.pixelSize
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                        Text {
                            objectName: "stateStatus-" + swatch.index
                            readonly property var labels: ({ none: "无", hovered: "悬停", focused: "聚焦", pressed: "按下", dragged: "拖动" })
                            text: (host.enabled ? labels[feedback.activeState] : "禁用")
                                + " · " + Math.round(feedback.activeOpacity * 100) + "%"
                            color: Theme.colors.onSurfaceVariant
                            font.family: Typography.labelMedium.family
                            font.pixelSize: Typography.labelMedium.pixelSize
                        }
                    }
                }
            }
            Text {
                text: "只显示一层：拖动 > 按下 > 聚焦 > 悬停。禁用时不显示状态层。"
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodySmall.family
                font.pixelSize: Typography.bodySmall.pixelSize
            }
        }

        ColumnLayout {
            visible: root.pageId === "RippleEffect"
            width: parent.width
            spacing: 16

            Text {
                text: "有界涟漪从按下点扩散，无界涟漪从中心扩散。用 Tab 聚焦后，按空格触发。"
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodyMedium.family
                font.pixelSize: Typography.bodyMedium.pixelSize
            }
            T.AbstractButton {
                id: rippleHost
                objectName: "rippleHost"
                Layout.fillWidth: true
                Layout.preferredHeight: 152
                enabled: root.ripple.enabled
                focusPolicy: Qt.StrongFocus
                text: "试按此处"
                Accessible.name: text
                opacity: enabled ? 1 : 0.38
                onDownChanged: {
                    if (down)
                        rippleDemo.startAt(pressX, pressY);
                    else
                        rippleDemo.finish();
                }
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        event.accepted = true;
                        if (!event.isAutoRepeat)
                            rippleHost.click();
                    }
                }
                background: Rectangle {
                    color: Theme.colors.primaryContainer
                    radius: root.ripple.round ? height / 2 : Appearance.rounding.small
                    border.width: rippleHost.visualFocus ? Appearance.button.focusThickness : 0
                    border.color: Theme.colors.secondary
                    MD3EComponents.RippleEffect {
                        id: rippleDemo
                        objectName: "rippleDemo"
                        bounded: root.ripple.bounded
                        anchors.fill: parent
                        color: Theme.colors.onPrimaryContainer
                        shapeRadius: parent.radius
                        fadeInDuration: Appearance.interaction.rippleFadeInDuration * root.ripple.speedFactor
                        expandDuration: Appearance.interaction.rippleExpandDuration * root.ripple.speedFactor
                        fadeOutDuration: Appearance.interaction.rippleFadeOutDuration * root.ripple.speedFactor
                    }
                }
                contentItem: Text {
                    text: rippleHost.text
                    color: Theme.colors.onPrimaryContainer
                    font.family: Typography.titleMedium.family
                    font.pixelSize: Typography.titleMedium.pixelSize
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
            Text {
                objectName: "rippleStatus"
                text: !rippleHost.enabled ? "已禁用" : !rippleDemo.active ? "等待按下"
                    : "扩散 " + Math.round(rippleDemo.progress * 100) + "% · 半径 " + Math.round(rippleDemo.currentRadius)
                        + " · 不透明度 " + (rippleDemo.alpha * rippleDemo.effectOpacity * 100).toFixed(1) + "%"
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                color: Theme.colors.onSurface
                font.family: Typography.labelLarge.family
                font.pixelSize: Typography.labelLarge.pixelSize
            }
            Text {
                text: "淡入 " + rippleDemo.fadeInDuration + " ms · 扩散 " + rippleDemo.expandDuration
                    + " ms · 淡出 " + rippleDemo.fadeOutDuration + " ms"
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodyMedium.family
                font.pixelSize: Typography.bodyMedium.pixelSize
            }
        }

        ButtonExample {
            objectName: "ButtonExample"
            visible: root.pageId === "Button"
            width: parent.width
            settings: root.button
            icons: false
            labels: root.optionLabels
        }

        ButtonExample {
            objectName: "IconButtonExample"
            visible: root.pageId === "IconButton"
            width: parent.width
            settings: root.iconButton
            icons: true
            labels: root.optionLabels
        }

        SplitButtonExample {
            objectName: "SplitButtonExample"
            visible: root.pageId === "SplitButton"
            width: parent.width
            settings: root.splitButton
        }

        ButtonGroupExample {
            objectName: "ButtonGroupExample"
            visible: root.pageId === "ButtonGroup"
            width: parent.width
            settings: root.buttonGroup
        }

        FabExample {
            objectName: "FloatingActionButtonExample"
            visible: root.pageId === "FloatingActionButton"
            width: parent.width
            settings: root.floatingActionButton
            extended: false
            labels: root.optionLabels
        }

        FabExample {
            objectName: "ExtendedFloatingActionButtonExample"
            visible: root.pageId === "ExtendedFloatingActionButton"
            width: parent.width
            settings: root.extendedFab
            extended: true
            labels: root.optionLabels
        }

        FabMenuExample {
            objectName: "FloatingActionButtonMenuExample"
            visible: root.pageId === "FloatingActionButtonMenu"
            width: parent.width
            settings: root.fabMenu
        }

        TooltipExample {
            objectName: "TooltipExample"
            visible: root.pageId === "Tooltip"
            width: parent.width
            settings: root.tooltip
        }

        BadgeExample {
            objectName: "BadgeExample"
            visible: root.pageId === "Badge"
            width: parent.width
            settings: root.badge
        }

        CardExample {
            objectName: "CardExample"
            visible: root.pageId === "Card"
            width: parent.width
            settings: root.card
        }

        MenuExample {
            objectName: "MenuExample"
            visible: root.pageId === "Menu"
            width: parent.width
            settings: root.menu
        }

        DatePickerExample {
            width: parent.width
            visible: root.pageId === "DatePicker"
            settings: root.datePicker
            backdrop: root.previewColor
        }

        TimePickerExample {
            width: parent.width
            visible: root.pageId === "TimePicker"
            settings: root.timePicker
            backdrop: root.previewColor
        }

        NavigationBarExample {
            width: parent.width
            visible: root.pageId === "NavigationBar"
            settings: root.navigationBar
            backdrop: root.previewColor
        }

        NavigationRailExample {
            id: railExample
            width: parent.width
            visible: root.pageId === "NavigationRail"
            settings: root.navigationRail
            backdrop: root.previewColor
        }

        TabsExample {
            width: parent.width
            visible: root.pageId === "Tabs"
            settings: root.tabs
            backdrop: root.previewColor
        }

        Rectangle {
            width: parent.width
            visible: root.pageId === "TextField"
            color: Theme.colors.surface
            implicitHeight: fieldExamples.implicitHeight
            TextFieldsExample {
                id: fieldExamples
                width: parent.width
                settings: root.textField
            }
        }

        ToolbarsExample {
            width: parent.width
            visible: root.pageId === "Toolbar"
            settings: root.toolbar
        }

        AppBarExample {
            width: parent.width
            visible: root.pageId === "AppBar"
            settings: root.appBar
            pages: root.pages
            onPageRequested: id => root.pageRequested(id)
        }

        SideSheetExample {
            width: parent.width
            visible: root.pageId === "SideSheet"
            settings: root.sideSheet
        }

        Loader {
            id: snackbarLoader
            width: parent.width
            active: root.pageId === "Snackbar"
            visible: active
            sourceComponent: SnackbarExample { settings: root.snackbar }
        }

        SliderExample {
            width: parent.width
            visible: root.pageId === "Slider"
            settings: root.slider
        }

        BottomSheetExample {
            width: parent.width
            visible: root.pageId === "BottomSheet"
            settings: root.bottomSheet
        }

        SearchExample {
            width: parent.width
            visible: root.pageId === "Search"
            settings: root.search
            pages: root.pages
        }

        ProgressIndicatorExample {
            width: parent.width
            visible: root.pageId === "ProgressIndicator"
            settings: root.progressIndicator
            backdrop: root.previewColor
        }

        LoadingIndicatorExample {
            width: parent.width
            visible: root.pageId === "LoadingIndicator"
            settings: root.loadingIndicator
            backdrop: root.previewColor
        }

        ListExample {
            width: parent.width
            visible: root.pageId === "List"
            settings: root.listSettings
            backdrop: root.previewColor
        }

        DividerExample {
            width: parent.width
            visible: root.pageId === "Divider"
            settings: root.divider
            backdrop: root.previewColor
        }

        DialogExample {
            width: parent.width
            visible: root.pageId === "Dialog"
            settings: root.dialog
            backdrop: root.previewColor
        }

        ChipExample {
            width: parent.width
            visible: root.pageId === "Chip"
            settings: root.chip
            backdrop: root.previewColor
        }

        ScrollFieldExample {
            width: parent.width
            visible: root.pageId === "ScrollField"
            settings: root.scrollField
            backdrop: root.previewColor
        }

        SwitchExample {
            width: parent.width
            visible: root.pageId === "Switch"
            settings: root.switchSettings
            backdrop: root.previewColor
        }

        RadioButtonExample {
            width: parent.width
            visible: root.pageId === "RadioButton"
            settings: root.radioButton
            backdrop: root.previewColor
        }

        CheckboxExample {
            width: parent.width
            visible: root.pageId === "Checkbox"
            settings: root.checkBox
            backdrop: root.previewColor
        }

        CarouselExample {
            width: parent.width
            visible: root.pageId === "Carousel"
            settings: root.carousel
            backdrop: root.previewColor
        }

    }
}
