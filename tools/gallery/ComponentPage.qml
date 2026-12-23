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
        extraSmall: "超小", small: "小", medium: "中", large: "大", extraLarge: "超大", fab: "标准",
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
        onToggleChanged: if (!toggle) currentButton.checked = false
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
        onToggleChanged: if (!toggle) currentIconButton.checked = false
        onActionIndexChanged: currentIconButton.checked = false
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
        property int clicks: 0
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
        property bool expanded: false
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
        property real preferredItemWidth: 280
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
                { text: "撤销", iconName: "undo", trailingText: "Ctrl+Z" },
                { text: "重做", iconName: "redo", trailingText: "Ctrl+Y", enabled: false },
                { text: "剪切", iconName: "content_cut", trailingText: "Ctrl+X", groupBreak: "gap" },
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

        ColumnLayout {
            visible: root.pageId === "Button"
            width: parent.width
            spacing: 16

            Text {
                text: (root.button.toggle ? "切换按钮" : "默认按钮") + " · "
                    + root.optionLabels[root.button.variant] + " / " + root.optionLabels[root.button.size] + " / " + root.optionLabels[root.button.shape]
                    + (root.button.toggle ? (currentButton.checked ? " / 已选中" : " / 未选中") : "")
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
                color: root.previewColor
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
                        text: root.optionLabels[modelData]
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
            visible: root.pageId === "SplitButton"
            width: parent.width
            spacing: 16
            Flickable {
                id: splitViewport
                objectName: "splitViewport"
                Layout.fillWidth: true
                Layout.preferredHeight: currentSplit.implicitHeight + 64
                contentWidth: currentSplit.implicitWidth > width ? currentSplit.implicitWidth + 12 : width
                contentHeight: height
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.horizontal: ScrollBar {}
                onWidthChanged: Qt.callLater(reveal)
                onContentWidthChanged: Qt.callLater(reveal)
                function reveal() {
                    if (contentWidth <= width) {
                        contentX = 0;
                        return;
                    }
                    const button = root.Window.window?.activeFocusItem;
                    if (!button || button.parent !== currentSplit)
                        return;
                    const left = currentSplit.x + button.x - 6;
                    const right = left + button.width + 12;
                    const target = right - left > width ? (left + right - width) / 2
                        : Math.max(right - width, Math.min(left, contentX));
                    contentX = Math.max(0, Math.min(contentWidth - width, target));
                }
                Connections {
                    target: root.Window.window
                    function onActiveFocusItemChanged() {
                        if (currentSplit.visible)
                            Qt.callLater(splitViewport.reveal);
                    }
                }
                Rectangle {
                    anchors.fill: parent
                    radius: Appearance.rounding.large
                    color: root.previewColor
                }
                MD3EComponents.SplitButton {
                    id: currentSplit
                    objectName: "currentSplitButton"
                    x: Math.round((splitViewport.contentWidth - width) / 2)
                    anchors.verticalCenter: parent.verticalCenter
                    text: "发送"
                    menuText: "更多发送选项"
                    iconOnly: root.splitButton.content === "icon"
                    iconName: root.splitButton.content === "text" ? "" : "send"
                    size: root.splitButton.size
                    variant: root.splitButton.variant
                    enabled: root.splitButton.enabled
                    LayoutMirroring.enabled: root.splitButton.rtl
                    menuVariant: root.splitButton.menuVariant
                    selectionMode: root.splitButton.selectionMode
                    items: root.splitButton.items
                    onClicked: root.splitButton.result = "主操作 · 发送 × " + (++root.splitButton.clicks)
                    onTriggered: path => {
                        root.splitButton.result = "菜单 · " + items[path[0]].text;
                    }
                }
            }
            Text {
                objectName: "splitStatus"
                Layout.fillWidth: true
                text: root.splitButton.result + (splitViewport.contentWidth > splitViewport.width
                    ? "\n可横向滚动或收起属性面板查看完整按钮" : "")
                wrapMode: Text.Wrap
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodyMedium.family
                font.pixelSize: Typography.bodyMedium.pixelSize
            }
        }

        ColumnLayout {
            visible: root.pageId === "ButtonGroup"
            width: parent.width
            spacing: 16

            Repeater {
                model: ["standard", "connected"]
                delegate: ColumnLayout {
                    id: row
                    required property string modelData
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: (currentButtonGroup.connected ? "连接按钮组" : "标准按钮组")
                            + " · " + root.optionLabels[currentButtonGroup.selectionMode] + " · 已选 " + currentButtonGroup.checkedButtons.length
                        Layout.fillWidth: true
                        wrapMode: Text.Wrap
                        color: Theme.colors.onSurface
                        font.family: Typography.titleMedium.family
                        font.pixelSize: Typography.titleMedium.pixelSize
                    }
                    Flickable {
                        id: groupViewport
                        objectName: row.modelData + "GroupViewport"
                        Layout.fillWidth: true
                        Layout.preferredHeight: currentButtonGroup.implicitHeight + 40
                        contentWidth: Math.max(width, currentButtonGroup.implicitWidth + 36)
                        contentHeight: height
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        ScrollBar.horizontal: ScrollBar { }

                        function revealButton() {
                            const button = currentButtonGroup.buttons.find(b => b.activeFocus);
                            if (!button)
                                return;
                            const left = button.mapToItem(contentItem, 0, 0).x - 6;
                            const right = left + button.width + 12;
                            contentX = Math.max(0, Math.min(contentWidth - width, Math.max(right - width, Math.min(contentX, left))));
                        }
                        onContentWidthChanged: Qt.callLater(revealButton)
                        Connections {
                            target: root.Window.window
                            function onActiveFocusItemChanged() {
                                if (currentButtonGroup.visible)
                                    Qt.callLater(groupViewport.revealButton);
                            }
                        }

                        Rectangle {
                            anchors.fill: parent
                            radius: Appearance.rounding.large
                            color: root.previewColor
                        }
                        MD3EComponents.ButtonGroup {
                            id: currentButtonGroup
                            objectName: row.modelData + "ButtonGroup"
                            variant: row.modelData
                            size: root.buttonGroup.size
                            shape: root.buttonGroup.shape
                            selectionMode: root.buttonGroup.selectionMode === "default"
                                ? (connected ? "single" : "independent") : root.buttonGroup.selectionMode
                            selectionRequired: selectionMode !== "independent" && root.buttonGroup.selectionRequired
                            mirrored: root.buttonGroup.mirrored
                            LayoutMirroring.enabled: mirrored
                            LayoutMirroring.childrenInherit: true
                            onMirroredChanged: Qt.callLater(groupViewport.revealButton)
                            enabled: root.buttonGroup.enabled
                            x: (groupViewport.contentWidth - width) / 2
                            anchors.verticalCenter: parent.verticalCenter

                            MD3EComponents.Button {
                                text: "日间"
                                variant: "tonal"
                                iconName: "light_mode"
                                checkable: true
                            }
                            MD3EComponents.Button {
                                text: "专注"
                                variant: "tonal"
                                iconName: "center_focus_strong"
                                checkable: true
                            }
                            MD3EComponents.IconButton {
                                text: "收藏"
                                iconName: "favorite"
                                variant: "tonal"
                                checkable: true
                            }
                        }
                    }
                }
            }
            Text {
                text: "方向键移动焦点，空格或回车激活。空间不足时可横向滚动。"
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodySmall.family
                font.pixelSize: Typography.bodySmall.pixelSize
            }
        }

        ColumnLayout {
            visible: root.pageId === "FloatingActionButton"
            width: parent.width
            spacing: 16

            Text {
                objectName: "fabStatus"
                text: root.optionLabels[currentFab.size] + " · " + root.optionLabels[currentFab.variant] + " · 标高 " + currentFab.elevation
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodyMedium.family
                font.pixelSize: Typography.bodyMedium.pixelSize
            }
            Rectangle {
                objectName: "fabPreviewSurface"
                Layout.fillWidth: true
                Layout.preferredHeight: 240
                radius: Appearance.rounding.large
                color: root.previewColor
                MD3EComponents.FloatingActionButton {
                    id: currentFab
                    objectName: "currentFloatingActionButton"
                    anchors.centerIn: parent
                    text: "创建内容"
                    iconName: "add"
                    size: root.floatingActionButton.size
                    variant: root.floatingActionButton.variant
                    enabled: root.floatingActionButton.enabled
                }
            }
            Text {
                objectName: "fabSizeReference"
                text: "FAB 56 × 56　·　Medium 80 × 80　·　Large 96 × 96"
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodyMedium.family
                font.pixelSize: Typography.bodyMedium.pixelSize
            }
            Text {
                text: "悬停或聚焦显示动作提示；空格或回车执行主要操作。"
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodySmall.family
                font.pixelSize: Typography.bodySmall.pixelSize
            }
        }

        ColumnLayout {
            visible: root.pageId === "ExtendedFloatingActionButton"
            width: parent.width
            spacing: 16

            Text {
                Layout.fillWidth: true
                text: root.optionLabels[extended.size] + " · " + root.optionLabels[extended.variant] + " · 标高 " + extended.elevation
                    + " · 已激活 " + root.extendedFab.clicks + " 次"
                wrapMode: Text.Wrap
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodyMedium.family
                font.pixelSize: Typography.bodyMedium.pixelSize
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 240
                radius: Appearance.rounding.large
                color: root.previewColor
                MD3EComponents.ExtendedFloatingActionButton {
                    id: extended
                    objectName: "currentExtendedFab"
                    anchors.centerIn: parent
                    text: "新建文档"
                    iconName: root.extendedFab.withIcon ? "add" : ""
                    size: root.extendedFab.size
                    variant: root.extendedFab.variant
                    enabled: root.extendedFab.enabled
                    expanded: root.extendedFab.expanded
                    LayoutMirroring.enabled: root.extendedFab.rtl
                    onClicked: root.extendedFab.clicks++
                }
            }
            MD3EComponents.Button {
                objectName: "extendedFab-expand"
                Layout.alignment: Qt.AlignHCenter
                variant: "tonal"
                enabled: extended.hasIcon
                text: extended.effectiveExpanded ? "收起为图标" : "展开文字"
                onClicked: root.extendedFab.expanded = !root.extendedFab.expanded
            }
            Text {
                Layout.fillWidth: true
                text: "Small 56　·　Medium 80　·　Large 96\n仅收起时显示操作提示。移除图标后始终显示文字。"
                wrapMode: Text.Wrap
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodyMedium.family
                font.pixelSize: Typography.bodyMedium.pixelSize
            }
        }

        ColumnLayout {
            visible: root.pageId === "FloatingActionButtonMenu"
            width: parent.width
            spacing: 16

            Text {
                objectName: "fabMenuStatus"
                text: "新建 · " + root.fabMenu.result
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodyMedium.family
                font.pixelSize: Typography.bodyMedium.pixelSize
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.max(180, Math.min(500, root.availableHeight - 156))
                radius: Appearance.rounding.large
                color: root.previewColor
                MD3EComponents.FloatingActionButtonMenu {
                    objectName: "currentFabMenu"
                    anchors.bottom: parent.bottom
                    anchors.right: parent.right
                    anchors.margins: 24
                    LayoutMirroring.enabled: root.fabMenu.rtl
                    text: "新建"
                    closeText: "关闭新建菜单"
                    iconName: "add"
                    size: root.fabMenu.size
                    variant: root.fabMenu.variant
                    enabled: root.fabMenu.enabled
                    actions: root.fabMenu.actions.slice(0, root.fabMenu.count)
                    onTriggered: index => root.fabMenu.result = actions[index].text
                }
            }
            Text {
                Layout.fillWidth: true
                text: "点击 + 展开，按 Tab 或方向键选择操作。按 Esc 或点菜单外部关闭。"
                wrapMode: Text.Wrap
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodyMedium.family
                font.pixelSize: Typography.bodyMedium.pixelSize
            }
        }

        ColumnLayout {
            visible: root.pageId === "Tooltip"
            width: parent.width
            spacing: 16

            Text {
                text: "普通工具提示用于补充图标按钮的简短标签；丰富工具提示可提供说明和最多两个操作。"
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodyMedium.family
                font.pixelSize: Typography.bodyMedium.pixelSize
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 300
                radius: Appearance.rounding.large
                color: root.previewColor

                RowLayout {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 64
                    spacing: 32

                    MD3EComponents.IconButton {
                        objectName: "plainTooltipAnchor"
                        text: "格式设置"
                        iconName: "tune"
                        variant: "tonal"
                    }
                    MD3EComponents.Button {
                        id: richTooltipAnchor
                        objectName: "richTooltipAnchor"
                        text: root.tooltip.expanded ? "隐藏说明" : "显示说明"
                        variant: "filled"
                        onClicked: root.tooltip.expanded = !root.tooltip.expanded

                        MD3EComponents.Tooltip {
                            objectName: "richTooltipPreview"
                            target: richTooltipAnchor
                            width: Math.min(implicitWidth, root.availableWidth - 24)
                            variant: "rich"
                            persistent: true
                            requested: root.tooltip.expanded
                            onClosed: root.tooltip.expanded = false
                            headline: root.tooltip.showHeadline ? "快速编辑" : ""
                            supportingText: "选中文字后，可调整字号、颜色和对齐方式。"
                            action1Text: root.tooltip.actions > 0 ? "了解更多" : ""
                            action2Text: root.tooltip.actions === 2 ? "关闭" : ""
                            onAction1Triggered: root.tooltip.result = "了解更多"
                            onAction2Triggered: root.tooltip.result = "关闭"
                        }
                    }
                }
            }
            Text {
                objectName: "tooltipActionStatus"
                text: root.tooltip.result
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodySmall.family
                font.pixelSize: Typography.bodySmall.pixelSize
            }
            Text {
                text: "悬停、长按或用 Tab 聚焦图标查看短提示。点击右侧按钮打开详细说明，有操作时按 Tab 进入。"
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodySmall.family
                font.pixelSize: Typography.bodySmall.pixelSize
            }
        }

        ColumnLayout {
            visible: root.pageId === "Badge"
            width: parent.width
            spacing: 16

            Text {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: currentBadge.active ? notifications.Accessible.description : "无未读通知"
                color: Theme.colors.onSurface
                font.family: Typography.titleMedium.family
                font.pixelSize: Typography.titleMedium.pixelSize
            }
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 168
                radius: Appearance.rounding.large
                color: root.previewColor

                MD3EComponents.IconButton {
                    id: notifications
                    objectName: "badgeHost"
                    anchors.centerIn: parent
                    text: "通知"
                    iconName: "notifications"
                    variant: "standard"
                    size: "medium"
                    Accessible.description: !currentBadge.active ? "" : root.badge.value === undefined ? "有新通知"
                        : typeof root.badge.value === "number" ? root.badge.value + " 条未读通知" : "状态：" + currentBadge.displayText
                    onClicked: root.badge.shown = false

                    Item {
                        id: iconBounds
                        z: 1
                        anchors.centerIn: parent
                        width: notifications.effectiveIconSize
                        height: width
                        LayoutMirroring.enabled: root.badge.rtl
                        MD3EComponents.Badge {
                            id: currentBadge
                            objectName: "currentBadge"
                            target: iconBounds
                            value: root.badge.value
                            shown: root.badge.shown
                        }
                    }
                }
            }
            Text {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: "点击通知图标标为已读，选择下方示例重新显示。"
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodySmall.family
                font.pixelSize: Typography.bodySmall.pixelSize
            }
            Flow {
                Layout.fillWidth: true
                spacing: 12
                Repeater {
                    model: [
                        { label: "圆点", value: undefined }, { label: "1", value: 1 },
                        { label: "12", value: 12 }, { label: "999", value: 999 },
                        { label: "1200", value: 1200 }, { label: "NEW", value: "NEW" },
                        { label: "0", value: 0 }
                    ]
                    delegate: ColumnLayout {
                        id: example
                        required property var modelData
                        spacing: 4
                        Item {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 20
                            MD3EComponents.Badge {
                                anchors.centerIn: parent
                                value: example.modelData.value
                            }
                        }
                        MD3EComponents.Button {
                            objectName: "badge-" + text
                            text: example.modelData.label
                            size: "extraSmall"
                            variant: root.badge.value === example.modelData.value ? "tonal" : "text"
                            onClicked: {
                                root.badge.value = example.modelData.value;
                                root.badge.shown = root.badge.value !== 0;
                            }
                        }
                    }
                }
            }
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

        CheckBoxExample {
            width: parent.width
            visible: root.pageId === "CheckBox"
            settings: root.checkBox
            backdrop: root.previewColor
        }

        CarouselExample {
            width: parent.width
            visible: root.pageId === "Carousel"
            settings: root.carousel
            backdrop: root.previewColor
        }

        ColumnLayout {
            visible: root.pageId === "Card"
            width: parent.width
            spacing: 16

            Text {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: !root.card.enabled ? "卡片已禁用，不响应操作"
                    : root.card.dragged ? "拖动状态预览，不响应点击"
                    : root.card.clickable ? "点击整张卡片，或聚焦后按空格或回车" : "卡片仅承载内容，请点击卡内按钮"
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodyMedium.family
                font.pixelSize: Typography.bodyMedium.pixelSize
            }
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: currentCard.implicitHeight + 64
                radius: Appearance.rounding.large
                color: root.previewColor

                MD3EComponents.Card {
                    id: currentCard
                    objectName: "currentCard"
                    anchors.centerIn: parent
                    width: Math.max(0, Math.min(360, parent.width - 48))
                    variant: root.card.variant
                    clickable: root.card.clickable
                    enabled: root.card.enabled
                    dragged: root.card.dragged
                    LayoutMirroring.enabled: root.card.rtl
                    LayoutMirroring.childrenInherit: true
                    Accessible.name: "查看湖畔徒步行程"
                    onClicked: root.card.activate("整卡")

                    ColumnLayout {
                        spacing: 12
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 96
                            radius: Appearance.rounding.small
                            color: Theme.colors.tertiaryContainer
                            MaterialSymbol {
                                anchors.centerIn: parent
                                iconSize: 48
                                text: "landscape"
                                color: Theme.colors.onTertiaryContainer
                                Accessible.ignored: true
                            }
                        }
                        Text {
                            Layout.fillWidth: true
                            text: "湖畔徒步"
                            color: currentCard.contentColor
                            font.family: Typography.titleLarge.family
                            font.pixelSize: Typography.titleLarge.pixelSize
                            wrapMode: Text.Wrap
                        }
                        Text {
                            Layout.fillWidth: true
                            text: "周六上午 9:00 从北门出发，沿湖步道全程约 6 公里。"
                            color: Theme.colors.onSurfaceVariant
                            font.family: Typography.bodyMedium.family
                            font.pixelSize: Typography.bodyMedium.pixelSize
                            wrapMode: Text.Wrap
                        }
                        MD3EComponents.Button {
                            objectName: "cardDetails"
                            Layout.alignment: Qt.AlignRight
                            visible: !currentCard.clickable
                            text: "查看行程"
                            onClicked: root.card.activate("卡内按钮")
                        }
                    }
                }
            }
            Text {
                objectName: "cardStatus"
                text: root.card.result
                color: Theme.colors.onSurfaceVariant
                font.family: Typography.bodyMedium.family
                font.pixelSize: Typography.bodyMedium.pixelSize
            }
        }

        ColumnLayout {
            visible: root.pageId === "Menu"
            width: parent.width
            spacing: 16

            Flow {
                Layout.fillWidth: true
                spacing: 8
                Repeater {
                    model: root.menu.examples
                    delegate: MD3EComponents.Button {
                        required property var modelData
                        required property int index
                        objectName: "menu-example-" + modelData.key
                        text: modelData.label
                        size: "extraSmall"
                        variant: root.menu.exampleIndex === index ? "tonal" : "text"
                        onClicked: root.menu.exampleIndex = index
                    }
                }
            }
            Rectangle {
                id: menuArea
                objectName: "menuArea"
                Layout.fillWidth: true
                Layout.preferredHeight: Math.max(168, Math.min(320, root.availableHeight - 208))
                radius: Appearance.rounding.large
                color: root.previewColor

                MD3EComponents.Button {
                    id: menuTrigger
                    objectName: "menuTrigger"
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: 20
                    LayoutMirroring.enabled: root.menu.rtl
                    text: root.menu.example.title
                    iconName: "arrow_drop_down"
                    down: pressed || currentMenu.visible
                    onClicked: currentMenu.open()
                    Keys.onDownPressed: currentMenu.open()
                    Keys.onUpPressed: currentMenu.open()

                    MD3EComponents.Menu {
                        id: currentMenu
                        objectName: "currentMenu"
                        target: menuTrigger
                        variant: root.menu.variant
                        selectionMode: root.menu.example.mode
                        items: root.menu.example.items
                        onTriggered: path => {
                            let entries = items;
                            const labels = [];
                            for (const index of path) {
                                const entry = entries[index];
                                labels.push(entry.text);
                                entries = entry.children;
                            }
                            menuStatus.text = "最近操作 · " + labels.join(" › ");
                        }
                    }
                }
                Text {
                    anchors.top: menuTrigger.bottom
                    anchors.topMargin: 12
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width - 32
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    visible: !currentMenu.visible
                    text: "点击按钮的不同位置，或在此区域右键打开菜单"
                    color: Theme.colors.onSurfaceVariant
                    font.family: Typography.bodyMedium.family
                    font.pixelSize: Typography.bodyMedium.pixelSize
                }
                TapHandler {
                    acceptedButtons: Qt.RightButton
                    onTapped: point => {
                        const pos = menuArea.mapToItem(menuTrigger, point.position);
                        currentMenu.popup(pos.x, pos.y);
                    }
                }
            }
            Text {
                id: menuStatus
                objectName: "menuStatus"
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                text: "尚未选择"
                color: Theme.colors.onSurface
                font.family: Typography.titleMedium.family
                font.pixelSize: Typography.titleMedium.pixelSize
            }
        }

        ColumnLayout {
            visible: root.pageId === "IconButton"
            width: parent.width
            spacing: 16

            Text {
                text: (root.iconButton.toggle ? "切换图标按钮" : "默认图标按钮") + " · "
                    + root.optionLabels[root.iconButton.variant] + " / " + root.optionLabels[root.iconButton.size]
                    + " / " + root.optionLabels[root.iconButton.shape] + " / " + root.optionLabels[root.iconButton.widthOption]
                    + (root.iconButton.toggle ? (currentIconButton.checked ? " / 已选中" : " / 未选中") : "")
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
                color: root.previewColor

                MD3EComponents.IconButton {
                    id: currentIconButton
                    objectName: "currentIconButton"
                    property int clickCount: 0
                    anchors.centerIn: parent
                    text: root.iconButton.action.label
                    iconName: root.iconButton.action.icon
                    variant: root.iconButton.variant
                    size: root.iconButton.size
                    widthOption: root.iconButton.widthOption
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
                    { key: "widthOption", title: "宽度", options: ["narrow", "uniform", "wide"] }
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
                                    text: "切换" + section.modelData.title + "为 " + root.optionLabels[sample.modelData]
                                    iconName: root.iconButton.action.icon
                                    variant: sample.key === "variant" ? sample.modelData : root.iconButton.variant
                                    shape: root.iconButton.shape
                                    size: sample.key === "size" ? sample.modelData : root.iconButton.size
                                    widthOption: sample.key === "widthOption" ? sample.modelData : root.iconButton.widthOption
                                    onClicked: root.iconButton[sample.key] = sample.modelData
                                }
                                Text {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: root.optionLabels[sample.modelData]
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
