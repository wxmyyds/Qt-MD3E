import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import MD3E.Theme
import MD3E.Components as MD3EComponents

// 属性调试面板：展示当前页面与主题状态，并提供交互状态开关。
ColumnLayout {
    id: root

    property string pageId: "tokens"
    required property string pageLabel
    required property var optionLabels
    required property QtObject stateLayer
    required property QtObject ripple
    required property QtObject button
    required property QtObject iconButton
    required property QtObject buttonGroup
    required property QtObject splitButton
    required property QtObject floatingActionButton
    required property QtObject extendedFab
    required property QtObject fabMenu
    required property QtObject tooltip
    required property QtObject badge
    required property QtObject menu
    required property QtObject card
    required property QtObject carousel
    required property QtObject checkBox
    required property QtObject radioButton
    required property QtObject switchSettings
    required property QtObject scrollField
    required property QtObject chip
    required property QtObject datePicker
    required property QtObject timePicker
    required property QtObject dialog
    required property QtObject divider
    required property QtObject listSettings
    required property QtObject loadingIndicator
    required property QtObject progressIndicator
    required property QtObject navigationBar
    required property QtObject navigationRail
    required property QtObject tabs
    required property QtObject textField
    required property QtObject toolbar
    required property QtObject search
    required property QtObject appBar
    required property QtObject bottomSheet
    required property QtObject sideSheet
    required property QtObject slider
    required property QtObject snackbar

    spacing: 10

    Text {
        text: "属性"
        color: Theme.colors.onSurface
        font.family: Typography.titleMedium.family
        font.pixelSize: Typography.titleMedium.pixelSize
        font.weight: Font.DemiBold
    }
    Text {
        objectName: "inspectorPageLabel"
        text: "页面：" + root.pageLabel
        color: Theme.colors.onSurfaceVariant
        font.family: Typography.bodySmall.family
        font.pixelSize: Typography.bodySmall.pixelSize
    }
    Text {
        text: "主题模式：" + (Theme.dark ? "深色" : "浅色")
        color: Theme.colors.onSurfaceVariant
        font.family: Typography.bodySmall.family
        font.pixelSize: Typography.bodySmall.pixelSize
    }
    Text {
        text: "配色方案：" + Theme.themeScheme
        color: Theme.colors.onSurfaceVariant
        font.family: Typography.bodySmall.family
        font.pixelSize: Typography.bodySmall.pixelSize
    }
    Text {
        text: "种子颜色：" + Theme.seedColor.toString()
        color: Theme.colors.onSurfaceVariant
        font.family: Typography.bodySmall.family
        font.pixelSize: Typography.bodySmall.pixelSize
    }
    Text {
        objectName: "effectiveColorSpec"
        text: "色彩规范：请求 " + Theme.colorSpec + " · 生效 " + Theme.effectiveColorSpec
        color: Theme.colors.onSurfaceVariant
        font.family: Typography.bodySmall.family
        font.pixelSize: Typography.bodySmall.pixelSize
    }

    GridLayout {
        visible: root.pageId === "StateLayer"
        Layout.fillWidth: true
        columns: 2
        columnSpacing: 8
        rowSpacing: 6

        Text {
            Layout.columnSpan: 2
            text: "状态开关"
            color: Theme.colors.onSurface
            font.family: Typography.titleSmall.family
            font.pixelSize: Typography.titleSmall.pixelSize
        }
        Repeater {
            model: [
                { label: "悬停", key: "hovered" },
                { label: "聚焦", key: "focused" },
                { label: "按下", key: "pressed" },
                { label: "拖动", key: "dragged" },
                { label: "禁用", key: "disabled" }
            ]
            delegate: MD3EComponents.Button {
                required property var modelData
                objectName: "state-" + modelData.key
                Layout.columnSpan: modelData.key === "disabled" ? 2 : 1
                Layout.fillWidth: true
                text: modelData.label
                checkable: true
                checked: root.stateLayer[modelData.key]
                onToggled: root.stateLayer[modelData.key] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "RippleEffect"
        Layout.fillWidth: true
        spacing: 6

        Repeater {
            model: [
                { label: "四倍慢放", key: "slow" },
                { label: "限制在容器内", key: "bounded" },
                { label: "胶囊圆角", key: "round" },
                { label: "启用预览", key: "enabled" }
            ]
            delegate: MD3EComponents.Button {
                required property var modelData
                objectName: "ripple-" + modelData.key
                Layout.fillWidth: true
                text: modelData.label
                checkable: true
                checked: root.ripple[modelData.key]
                onToggled: root.ripple[modelData.key] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "Button"
        Layout.fillWidth: true
        spacing: 6

        MD3EComponents.Button {
            objectName: "toggleMode"
            Layout.fillWidth: true
            text: root.button.variant === "text" ? "文字样式不支持切换" : "切换按钮"
            enabled: root.button.variant !== "text"
            checkable: true
            checked: root.button.toggle
            onToggled: root.button.toggle = checked
        }
        MD3EComponents.Button {
            objectName: "squareMode"
            Layout.fillWidth: true
            text: "方形外观"
            checkable: true
            checked: root.button.shape === "square"
            onToggled: root.button.shape = checked ? "square" : "round"
        }
        MD3EComponents.Button {
            objectName: "leadingIcon"
            Layout.fillWidth: true
            text: "前置图标"
            checkable: true
            checked: root.button.withIcon
            onToggled: root.button.withIcon = checked
        }
        MD3EComponents.Button {
            objectName: "enablePreview"
            Layout.fillWidth: true
            text: "启用预览"
            checkable: true
            checked: root.button.enabled
            onToggled: root.button.enabled = checked
        }
    }

    ColumnLayout {
        visible: root.pageId === "IconButton"
        Layout.fillWidth: true
        spacing: 6

        MD3EComponents.Button {
            objectName: "iconToggleMode"
            Layout.fillWidth: true
            text: "切换按钮"
            checkable: true
            checked: root.iconButton.toggle
            onToggled: root.iconButton.toggle = checked
        }
        MD3EComponents.Button {
            objectName: "iconSquareMode"
            Layout.fillWidth: true
            text: "方形外观"
            checkable: true
            checked: root.iconButton.shape === "square"
            onToggled: root.iconButton.shape = checked ? "square" : "round"
        }
        MD3EComponents.Button {
            objectName: "iconEnablePreview"
            Layout.fillWidth: true
            text: "启用预览"
            checkable: true
            checked: root.iconButton.enabled
            onToggled: root.iconButton.enabled = checked
        }
        RowLayout {
            Layout.fillWidth: true
            Repeater {
                model: root.iconButton.actions
                delegate: MD3EComponents.Button {
                    required property var modelData
                    required property int index
                    objectName: "action-" + modelData.icon
                    Layout.fillWidth: true
                    text: modelData.label
                    size: "extraSmall"
                    variant: root.iconButton.actionIndex === index ? "tonal" : "text"
                    onClicked: root.iconButton.actionIndex = index
                }
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "ButtonGroup"
        Layout.fillWidth: true
        spacing: 6

        Text {
            text: "按钮组"
            color: Theme.colors.onSurface
            font.family: Typography.titleSmall.family
            font.pixelSize: Typography.titleSmall.pixelSize
        }
        Repeater {
            model: ["extraSmall", "small", "medium", "large", "extraLarge"]
            delegate: MD3EComponents.Button {
                required property string modelData
                objectName: "group-size-" + modelData
                Layout.fillWidth: true
                text: "尺寸 · " + root.optionLabels[modelData]
                variant: root.buttonGroup.size === modelData ? "tonal" : "text"
                onClicked: root.buttonGroup.size = modelData
            }
        }
        Repeater {
            model: ["round", "square"]
            delegate: MD3EComponents.Button {
                required property string modelData
                objectName: "group-shape-" + modelData
                Layout.fillWidth: true
                text: "外形 · " + root.optionLabels[modelData]
                variant: root.buttonGroup.shape === modelData ? "tonal" : "text"
                onClicked: root.buttonGroup.shape = modelData
            }
        }
        Repeater {
            model: ["default", "single", "multiple"]
            delegate: MD3EComponents.Button {
                required property string modelData
                objectName: "group-selection-" + modelData
                Layout.fillWidth: true
                text: modelData === "default" ? "默认 · 标准组独立 / 连接组单选" : "选择 · " + root.optionLabels[modelData]
                variant: root.buttonGroup.selectionMode === modelData ? "tonal" : "text"
                onClicked: root.buttonGroup.selectionMode = modelData
            }
        }
        Repeater {
            model: [
                { label: "必须保留选择", key: "selectionRequired" },
                { label: "从右向左（RTL）", key: "mirrored" },
                { label: "启用按钮组", key: "enabled" }
            ]
            delegate: MD3EComponents.Button {
                required property var modelData
                objectName: "group-" + modelData.key
                Layout.fillWidth: true
                text: modelData.label
                checkable: true
                checked: root.buttonGroup[modelData.key]
                onToggled: root.buttonGroup[modelData.key] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "SplitButton"
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            model: [
                { key: "size", label: "尺寸", values: ["extraSmall", "small", "medium", "large", "extraLarge"] },
                { key: "variant", label: "按钮样式", values: ["filled", "tonal", "outlined", "elevated"] },
                { key: "content", label: "主操作", values: ["text", "both", "icon"], labels: ["文字", "图文", "图标"] },
                { key: "menuVariant", label: "菜单样式", values: ["standard", "vibrant"] },
                { key: "selectionMode", label: "菜单操作", values: ["action", "single", "multiple"], labels: ["操作", "单选", "多选"] }
            ]
            delegate: ColumnLayout {
                id: section
                required property var modelData
                Layout.fillWidth: true
                Text {
                    text: section.modelData.label
                    color: Theme.colors.onSurface
                    font.family: Typography.titleSmall.family
                    font.pixelSize: Typography.titleSmall.pixelSize
                }
                Flow {
                    Layout.fillWidth: true
                    Layout.preferredHeight: implicitHeight
                    spacing: 4
                    Repeater {
                        model: section.modelData.values
                        delegate: MD3EComponents.Button {
                            required property string modelData
                            required property int index
                            objectName: "split-" + section.modelData.key + "-" + modelData
                            text: section.modelData.labels ? section.modelData.labels[index] : root.optionLabels[modelData]
                            variant: root.splitButton[section.modelData.key] === modelData ? "tonal" : "text"
                            size: "extraSmall"
                            onClicked: root.splitButton[section.modelData.key] = modelData
                        }
                    }
                }
            }
        }
        Repeater {
            model: ["rtl", "enabled"]
            delegate: MD3EComponents.Button {
                required property string modelData
                objectName: "split-" + modelData
                Layout.fillWidth: true
                text: modelData === "rtl" ? "从右向左（RTL）" : "启用拆分按钮"
                checkable: true
                checked: root.splitButton[modelData]
                onToggled: root.splitButton[modelData] = checked
            }
        }
    }

    ColumnLayout {
        id: fabPanel
        readonly property bool extended: root.pageId === "ExtendedFloatingActionButton"
        readonly property bool menu: root.pageId === "FloatingActionButtonMenu"
        readonly property QtObject settings: menu ? root.fabMenu : extended ? root.extendedFab : root.floatingActionButton
        visible: menu || extended || root.pageId === "FloatingActionButton"
        Layout.fillWidth: true
        spacing: 6

        Repeater {
            model: fabPanel.menu ? 5 : 0
            delegate: MD3EComponents.Button {
                required property int index
                Layout.fillWidth: true
                objectName: "fabMenu-count-" + (index + 2)
                text: "操作数量 · " + (index + 2)
                variant: root.fabMenu.count === index + 2 ? "tonal" : "text"
                onClicked: root.fabMenu.count = index + 2
            }
        }
        Repeater {
            model: fabPanel.menu ? [{key: "disableSecond", label: "禁用第二项", menu: true},
                                    {key: "rtl", label: "从右向左", menu: true}]
                : fabPanel.extended ? [{key: "withIcon", label: "显示图标"}, {key: "rtl", label: "从右向左"}] : []
            delegate: MD3EComponents.Button {
                required property var modelData
                Layout.fillWidth: true
                readonly property QtObject options: modelData.menu ? root.fabMenu : root.extendedFab
                objectName: (modelData.menu ? "fabMenu-" : "extendedFab-") + modelData.key
                text: modelData.label
                checkable: true
                checked: options[modelData.key]
                onToggled: options[modelData.key] = checked
            }
        }
        Repeater {
            model: fabPanel.extended ? ["small", "medium", "large"] : ["fab", "medium", "large"]
            delegate: MD3EComponents.Button {
                required property string modelData
                Layout.fillWidth: true
                objectName: "fab-size-" + modelData
                text: "尺寸 · " + root.optionLabels[modelData]
                variant: fabPanel.settings.size === modelData ? "tonal" : "text"
                onClicked: fabPanel.settings.size = modelData
            }
        }
        Repeater {
            model: ["primaryContainer", "secondaryContainer", "tertiaryContainer", "primary", "secondary", "tertiary"]
            delegate: MD3EComponents.Button {
                required property string modelData
                Layout.fillWidth: true
                objectName: "fab-variant-" + modelData
                text: "配色 · " + root.optionLabels[modelData]
                variant: fabPanel.settings.variant === modelData ? "tonal" : "text"
                onClicked: fabPanel.settings.variant = modelData
            }
        }
        MD3EComponents.Button {
            objectName: "fab-enablePreview"
            Layout.fillWidth: true
            text: "启用 FAB"
            checkable: true
            checked: fabPanel.settings.enabled
            onToggled: fabPanel.settings.enabled = checked
        }
    }

    ColumnLayout {
        visible: root.pageId === "Tooltip"
        Layout.fillWidth: true
        spacing: 6

        MD3EComponents.Button {
            objectName: "tooltipHeadlineToggle"
            Layout.fillWidth: true
            text: "显示丰富工具提示的标题"
            checkable: true
            checked: root.tooltip.showHeadline
            onToggled: root.tooltip.showHeadline = checked
        }
        Repeater {
            model: 3
            delegate: MD3EComponents.Button {
                required property int index
                objectName: "tooltipActions-" + index
                Layout.fillWidth: true
                text: "文字操作 · " + index
                variant: root.tooltip.actions === index ? "tonal" : "text"
                onClicked: root.tooltip.actions = index
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "Badge"
        Layout.fillWidth: true
        spacing: 6

        MD3EComponents.Button {
            objectName: "badgeShown"
            Layout.fillWidth: true
            text: "显示徽标"
            checkable: true
            enabled: root.badge.value !== 0
            checked: root.badge.shown
            onToggled: root.badge.shown = checked
        }
        MD3EComponents.Button {
            objectName: "badgeMirror"
            Layout.fillWidth: true
            text: "从右向左（RTL）"
            checkable: true
            checked: root.badge.rtl
            onToggled: root.badge.rtl = checked
        }
    }

    ColumnLayout {
        visible: root.pageId === "Card"
        Layout.fillWidth: true
        spacing: 6

        Flow {
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: ["filled", "elevated", "outlined"]
                delegate: MD3EComponents.Button {
                    required property string modelData
                    objectName: "card-variant-" + modelData
                    text: root.optionLabels[modelData] + "卡片"
                    size: "extraSmall"
                    variant: root.card.variant === modelData ? "tonal" : "text"
                    onClicked: root.card.variant = modelData
                }
            }
        }
        Repeater {
            model: ["clickable", "dragged", "enabled", "rtl"]
            delegate: MD3EComponents.Button {
                required property int index
                required property string modelData
                objectName: "card-" + modelData
                Layout.fillWidth: true
                text: ["整卡点击", "预览拖动状态", "启用", "从右向左（RTL）"][index]
                checkable: true
                checked: root.card[modelData]
                onToggled: root.card[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "DatePicker"
        Layout.fillWidth: true
        spacing: 6
        Flow {
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: ["docked", "modal", "input"]
                delegate: MD3EComponents.Button {
                    required property string modelData
                    required property int index
                    objectName: "date-" + modelData
                    text: ["停靠式日期选择器", "模态日期选择器", "模态日期输入框"][index]
                    size: "extraSmall"
                    variant: root.datePicker.variant === modelData ? "tonal" : "text"
                    onClicked: root.datePicker.variant = modelData
                }
            }
        }
        Repeater {
            model: ["range", "bounded", "english", "rtl", "enabled"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "date-" + modelData
                Layout.fillWidth: true
                visible: modelData !== "range" || root.datePicker.variant !== "docked"
                text: ["选择日期范围", "限制在本年", "美国日期格式", "从右向左（RTL）", "启用"][index]
                checkable: true
                checked: root.datePicker[modelData]
                onToggled: root.datePicker[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "TimePicker"
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            model: ["variant", "hourCycle"]
            delegate: Flow {
                id: timeChoice
                required property string modelData
                readonly property bool isVariant: modelData === "variant"
                Layout.fillWidth: true
                spacing: 4
                Repeater {
                    model: timeChoice.isVariant ? ["scroll", "input", "dial"] : ["auto", "h12", "h24"]
                    delegate: MD3EComponents.Button {
                        required property string modelData
                        required property int index
                        objectName: "time-" + modelData
                        text: timeChoice.isVariant ? ["滚轮时间选择器", "输入式时间选择器", "表盘时间选择器"][index] : ["自动", "12 小时", "24 小时"][index]
                        size: "extraSmall"
                        variant: root.timePicker[timeChoice.modelData] === modelData ? "tonal" : "text"
                        onClicked: root.timePicker[timeChoice.modelData] = modelData
                    }
                }
            }
        }
        Repeater {
            model: ["modal", "english", "rtl", "enabled"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "time-" + modelData
                Layout.fillWidth: true
                visible: modelData !== "modal" || root.timePicker.variant !== "dial"
                text: ["模态对话框", "美国时间格式", "从右向左（RTL）", "启用"][index]
                checkable: true
                checked: root.timePicker[modelData]
                onToggled: root.timePicker[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "NavigationBar"
        Layout.fillWidth: true
        spacing: 6
        RowLayout {
            Layout.fillWidth: true
            Repeater {
                model: [["vertical", "垂直导航项"], ["horizontal", "水平导航项"]]
                delegate: MD3EComponents.Button {
                    required property var modelData
                    objectName: "navbar-orientation-" + modelData[0]
                    Layout.fillWidth: true
                    text: modelData[1]
                    variant: root.navigationBar.itemOrientation === modelData[0] ? "tonal" : "text"
                    onClicked: root.navigationBar.itemOrientation = modelData[0]
                }
            }
        }
        Flow {
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: [["auto", "自动排布"], ["equalWeight", "等宽平分"], ["centered", "居中聚合"]]
                delegate: MD3EComponents.Button {
                    required property var modelData
                    objectName: "navbar-arrangement-" + modelData[0]
                    size: "extraSmall"
                    text: modelData[1]
                    variant: root.navigationBar.arrangement === modelData[0] ? "tonal" : "text"
                    onClicked: root.navigationBar.arrangement = modelData[0]
                }
            }
        }
        Flow {
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: root.navigationBar.itemOrientation === "horizontal" ? [3, 4, 5, 6] : [3, 4, 5]
                delegate: MD3EComponents.Button {
                    required property int modelData
                    objectName: "navbar-count-" + modelData
                    size: "extraSmall"
                    text: modelData + " 项"
                    variant: root.navigationBar.destinationCount === modelData ? "tonal" : "text"
                    onClicked: root.navigationBar.destinationCount = modelData
                }
            }
        }
        Flow {
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: [[1.0, "100% 字号"], [1.5, "150% 字号"], [2.0, "200% 字号"]]
                delegate: MD3EComponents.Button {
                    required property var modelData
                    required property int index
                    objectName: "navbar-scale-" + index
                    size: "extraSmall"
                    text: modelData[1]
                    variant: Math.abs(root.navigationBar.textScale - modelData[0]) < 0.01 ? "tonal" : "text"
                    onClicked: root.navigationBar.textScale = modelData[0]
                }
            }
        }
        Repeater {
            model: ["showBadges", "showFab", "disableThird", "enabled", "rtl"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "navbar-" + modelData
                Layout.fillWidth: true
                text: ["显示徽标（圆点与数字）", "显示上方右对齐 FAB", "禁用第 3 个目的地", "启用", "从右向左（RTL）"][index]
                checkable: true
                checked: root.navigationBar[modelData]
                onToggled: root.navigationBar[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "NavigationRail"
        Layout.fillWidth: true
        spacing: 6
        MD3EComponents.Button {
            objectName: "navrail-expanded"
            Layout.fillWidth: true
            text: root.navigationRail.expanded ? "收起导航轨" : "展开导航轨"
            onClicked: root.navigationRail.toggle()
        }
        Flow {
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: [1, 1.5, 2]
                delegate: MD3EComponents.Button {
                    required property real modelData
                    required property int index
                    objectName: "navrail-scale-" + index
                    text: (modelData * 100) + "% 字号"
                    size: "extraSmall"
                    variant: root.navigationRail.textScale === modelData ? "tonal" : "text"
                    onClicked: root.navigationRail.textScale = modelData
                }
            }
        }
        Repeater {
            model: [
                ["modal", "模态展开"], ["hideOnCollapse", "收起时隐藏"],
                ["narrow", "窄导航轨（80 dp）"], ["centered", "目的地垂直居中"],
                ["showMenu", "内嵌菜单按钮"], ["dividerVisible", "显示分隔线"],
                ["fullWidthIndicator", "展开时使用全宽指示器"], ["showFab", "内嵌新建歌单 FAB"],
                ["showBadges", "显示圆点和数字徽标"], ["showSecondary", "展开时显示次级目的地"],
                ["rtl", "从右向左（RTL）"]
            ]
            delegate: MD3EComponents.Button {
                required property var modelData
                objectName: "navrail-" + modelData[0]
                Layout.fillWidth: true
                text: modelData[1]
                checkable: true
                checked: root.navigationRail[modelData[0]]
                onToggled: {
                    if (modelData[0] === "modal" && root.navigationRail.expanded)
                        root.navigationRail.toggle();
                    root.navigationRail[modelData[0]] = checked;
                }
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "ProgressIndicator"
        Layout.fillWidth: true
        spacing: 6
        RowLayout {
            Layout.fillWidth: true
            Repeater {
                model: [["linear", "线性"], ["circular", "圆形"]]
                delegate: MD3EComponents.Button {
                    required property var modelData
                    objectName: "progress-variant-" + modelData[0]
                    Layout.fillWidth: true
                    text: modelData[1]
                    variant: root.progressIndicator.variant === modelData[0] ? "tonal" : "text"
                    onClicked: root.progressIndicator.variant = modelData[0]
                }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Repeater {
                model: [[false, "平直"], [true, "波浪"]]
                delegate: MD3EComponents.Button {
                    required property var modelData
                    objectName: modelData[0] ? "progress-wavy" : "progress-flat"
                    Layout.fillWidth: true
                    text: modelData[1]
                    variant: root.progressIndicator.wavy === modelData[0] ? "tonal" : "text"
                    onClicked: root.progressIndicator.wavy = modelData[0]
                }
            }
        }
        Flow {
            visible: root.progressIndicator.variant === "circular"
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: ["紧凑", "默认", "大尺寸"]
                delegate: MD3EComponents.Button {
                    required property string modelData
                    required property int index
                    objectName: "progress-size-" + index
                    size: "extraSmall"
                    text: modelData
                    variant: root.progressIndicator.sizeIndex === index ? "tonal" : "text"
                    onClicked: root.progressIndicator.sizeIndex = index
                }
            }
        }
        Repeater {
            model: ["indeterminate", "thick", "trackVisible", "stopIndicatorVisible", "running", "delayed", "rtl"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "progress-" + modelData
                Layout.fillWidth: true
                visible: (modelData !== "stopIndicatorVisible" || (root.progressIndicator.variant === "linear" && !root.progressIndicator.indeterminate))
                    && ((modelData !== "running" && modelData !== "delayed") || root.progressIndicator.indeterminate)
                text: ["不确定模式（Indeterminate）", "加粗线宽示例（8 dp）", "显示背景轨道", "显示末端停止点", "运行中", "延迟 200 ms 显示", "从右向左（RTL）"][index]
                checkable: true
                checked: root.progressIndicator[modelData]
                onToggled: root.progressIndicator[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "LoadingIndicator"
        Layout.fillWidth: true
        spacing: 6
        RowLayout {
            Layout.fillWidth: true
            Repeater {
                model: [false, true]
                delegate: MD3EComponents.Button {
                    required property bool modelData
                    objectName: modelData ? "loading-contained" : "loading-default"
                    Layout.fillWidth: true
                    text: modelData ? "带容器" : "默认"
                    variant: root.loadingIndicator.contained === modelData ? "tonal" : "text"
                    onClicked: root.loadingIndicator.contained = modelData
                }
            }
        }
        Flow {
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: ["24 dp", "48 dp", "96 dp", "144 dp"]
                delegate: MD3EComponents.Button {
                    required property string modelData
                    required property int index
                    objectName: "loading-size-" + index
                    size: "extraSmall"
                    text: modelData
                    variant: root.loadingIndicator.sizeIndex === index ? "tonal" : "text"
                    onClicked: root.loadingIndicator.sizeIndex = index
                }
            }
        }
        Repeater {
            model: ["determinate", "running", "delayed", "rtl"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "loading-" + modelData
                Layout.fillWidth: true
                visible: (modelData !== "running" && modelData !== "delayed") || !root.loadingIndicator.determinate
                text: ["进度驱动（0–100%）", "运行中", "延迟 200 ms 显示", "从右向左（RTL）"][index]
                checkable: true
                checked: root.loadingIndicator[modelData]
                onToggled: root.loadingIndicator[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "List"
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            model: ["variant", "selectionMode"]
            delegate: Flow {
                id: listOptions
                required property string modelData
                Layout.fillWidth: true
                spacing: 4
                readonly property bool style: modelData === "variant"
                Repeater {
                    model: listOptions.style ? ["standard", "segmented"]
                        : ["singleAction", "multiAction", "singleSelect", "multiSelect", "readOnly"]
                    delegate: MD3EComponents.Button {
                        required property string modelData
                        required property int index
                        objectName: "list-" + modelData
                        text: listOptions.style ? ["标准", "分段"][index]
                            : ["单操作", "多操作", "单选", "多选", "只读"][index]
                        variant: root.listSettings[listOptions.modelData] === modelData ? "tonal" : "text"
                        onClicked: root.listSettings[listOptions.modelData] = modelData
                    }
                }
            }
        }
        Repeater {
            model: ["expandable", "dividers", "disabled", "dragged", "rtl", "longList"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "list-" + modelData
                Layout.fillWidth: true
                visible: (modelData !== "expandable" || root.listSettings.selectionMode === "singleAction")
                    && (modelData !== "dividers" || root.listSettings.variant === "standard")
                text: ["允许展开首项", "显示分隔线", "禁用第三项", "第二项拖动状态", "从右向左（RTL）", "长列表"][index]
                checkable: true
                checked: root.listSettings[modelData]
                onToggled: root.listSettings[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "Divider"
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            model: ["vertical", "startInset", "endInset", "thick", "accent", "rtl"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "divider-" + modelData
                Layout.fillWidth: true
                text: ["垂直分隔线", root.divider.vertical ? "顶部缩进" : "起始端缩进",
                       root.divider.vertical ? "底部缩进" : "末端缩进", "线厚 2 dp", "使用主色", "从右向左（RTL）"][index]
                checkable: true
                checked: root.divider[modelData]
                onToggled: root.divider[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "Dialog"
        Layout.fillWidth: true
        spacing: 6
        RowLayout {
            Layout.fillWidth: true
            Repeater {
                model: ["basic", "fullScreen"]
                delegate: MD3EComponents.Button {
                    required property string modelData
                    objectName: "dialog-" + modelData
                    Layout.fillWidth: true
                    text: modelData === "basic" ? "基本对话框" : "全屏对话框"
                    variant: root.dialog.variant === modelData ? "tonal" : "text"
                    onClicked: root.dialog.variant = modelData
                }
            }
        }
        Repeater {
            model: ["alert", "withIcon", "confirmOnly", "longActions", "longContent",
                    "dismissOnClickOutside", "confirmEnabled", "rtl"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "dialog-" + modelData
                Layout.fillWidth: true
                visible: root.dialog.variant === "basic"
                    || ["longContent", "rtl"].includes(modelData)
                enabled: modelData === "confirmOnly" ? root.dialog.confirmEnabled
                    : modelData !== "dismissOnClickOutside" || !root.dialog.alert
                text: ["必须选择操作才能关闭", "显示图标", "仅确认按钮", "长按钮文字", "长内容滚动",
                       "点击外部关闭", "启用确认按钮", "从右向左（RTL）"][index]
                checkable: true
                checked: root.dialog[modelData]
                onToggled: root.dialog[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "Chip"
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            model: ["variant", "trailingAction"]
            delegate: Flow {
                id: chipChoice
                required property string modelData
                Layout.fillWidth: true
                visible: modelData === "variant" || root.chip.variant === "filter"
                spacing: 4
                Repeater {
                    model: chipChoice.modelData === "variant" ? ["filter", "input"] : ["none", "menu", "remove"]
                    delegate: MD3EComponents.Button {
                        required property string modelData
                        required property int index
                        objectName: "chip-" + modelData
                        text: chipChoice.modelData === "variant" ? ["筛选标签", "输入标签"][index] : ["无", "菜单", "移除"][index]
                        size: "extraSmall"
                        variant: root.chip[chipChoice.modelData] === modelData ? "tonal" : "text"
                        onClicked: root.chip[chipChoice.modelData] = modelData
                    }
                }
            }
        }
        Repeater {
            model: ["checked", "withIcon", "avatar", "showCheckmark", "elevated", "compactMenu", "dragged", "enabled", "rtl", "single"]
            delegate: MD3EComponents.Button {
                required property int index
                required property string modelData
                objectName: "chip-" + modelData
                Layout.fillWidth: true
                text: ["选中", "前置图标", "人物头像", "选中勾号", "抬升样式", "整片打开菜单", "预览拖动状态", "启用", "从右向左（RTL）", "筛选组单选"][index]
                visible: {
                    const input = root.chip.variant === "input";
                    switch (modelData) {
                    case "avatar": return input;
                    case "withIcon": return !input || !root.chip.avatar;
                    case "compactMenu": return !input && root.chip.trailingAction === "menu";
                    case "elevated": return !input;
                    case "showCheckmark": return !input || root.chip.avatar || root.chip.withIcon;
                    default: return true;
                    }
                }
                size: "extraSmall"
                checkable: true
                checked: root.chip[modelData]
                onToggled: root.chip[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "Slider"
        Layout.fillWidth: true
        spacing: 6

        Text {
            text: "尺寸"
            color: Theme.colors.onSurfaceVariant
            font.family: Typography.bodyMedium.family
            font.pixelSize: Typography.bodyMedium.pixelSize
        }
        Flow {
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: ["extraSmall", "small", "medium", "large", "extraLarge"]
                delegate: MD3EComponents.Button {
                    required property string modelData
                    objectName: "slider-size-" + modelData
                    text: root.optionLabels[modelData]
                    size: "extraSmall"
                    variant: root.slider.size === modelData ? "tonal" : "text"
                    onClicked: root.slider.size = modelData
                }
            }
        }
        Repeater {
            model: ["discrete", "showValueIndicator", "showStopIndicator", "insetIcon", "enabled", "rtl"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "slider-" + modelData
                Layout.fillWidth: true
                text: ["步进刻度", "数值气泡", "终点止点", "内嵌图标（M/L/XL）", "启用", "从右向左（RTL）"][index]
                size: "extraSmall"
                checkable: true
                checked: root.slider[modelData]
                onToggled: root.slider[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "Snackbar"
        Layout.fillWidth: true
        spacing: 6

        Repeater {
            model: ["none", "undo", "long"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "snackbar-action-" + modelData
                Layout.fillWidth: true
                text: ["无操作", "撤销", "长操作另起一行"][index]
                variant: root.snackbar.action === modelData ? "tonal" : "text"
                enabled: !root.snackbar.busy
                onClicked: root.snackbar.action = modelData
            }
        }
        Text {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            text: root.snackbar.busy ? "所有消息结束后可切换操作类型。"
                : root.snackbar.action === "none" ? "消息将自动消失。" : "消息将保留至撤销或关闭。"
            color: Theme.colors.onSurfaceVariant
            font.family: Typography.bodySmall.family
            font.pixelSize: Typography.bodySmall.pixelSize
        }
        Repeater {
            model: ["twoLines", "withDismissAction", "rtl"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "snackbar-" + modelData
                Layout.fillWidth: true
                text: ["双行消息", "显示关闭按钮", "从右向左（RTL）"][index]
                checkable: true
                checked: root.snackbar[modelData]
                onToggled: root.snackbar[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "SideSheet"
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            model: ["auto", "standard", "modal"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "sidesheet-" + modelData
                Layout.fillWidth: true
                text: ["自动适配", "标准侧边面板", "模态侧边面板"][index]
                size: "extraSmall"
                variant: root.sideSheet.variant === modelData ? "tonal" : "text"
                onClicked: root.sideSheet.variant = modelData
            }
        }
        Repeater {
            model: ["detached", "rtl", "withBack", "longContent", "showDivider"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "sidesheet-" + modelData
                Layout.fillWidth: true
                text: ["悬离边缘", "从右向左（RTL）", "子页与返回按钮", "长内容", "分隔线"][index]
                size: "extraSmall"
                checkable: true
                checked: root.sideSheet[modelData]
                onToggled: root.sideSheet[modelData] = checked
            }
        }
        Text {
            text: "面板宽度"
            color: Theme.colors.onSurfaceVariant
            font.family: Typography.bodyMedium.family
            font.pixelSize: Typography.bodyMedium.pixelSize
        }
        RowLayout {
            Layout.fillWidth: true
            Repeater {
                model: [256, 320, 400]
                delegate: MD3EComponents.Button {
                    required property int modelData
                    objectName: "sidesheet-width-" + modelData
                    Layout.fillWidth: true
                    text: String(modelData)
                    size: "extraSmall"
                    variant: root.sideSheet.sheetWidth === modelData ? "tonal" : "text"
                    onClicked: root.sideSheet.sheetWidth = modelData
                }
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "BottomSheet"
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            model: ["standard", "modal"]
            delegate: MD3EComponents.Button {
                required property string modelData
                objectName: "bottomsheet-" + modelData
                Layout.fillWidth: true
                text: modelData === "standard" ? "标准底部面板" : "模态底部面板"
                size: "extraSmall"
                variant: root.bottomSheet.variant === modelData ? "tonal" : "text"
                onClicked: root.bottomSheet.variant = modelData
            }
        }
        Repeater {
            model: ["longContent", "withHandle", "gesturesEnabled", "rtl"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "bottomsheet-" + modelData
                Layout.fillWidth: true
                text: ["长内容", "显示拖动手柄", "启用拖动手势", "从右向左（RTL）"][index]
                size: "extraSmall"
                checkable: true
                checked: root.bottomSheet[modelData]
                onToggled: root.bottomSheet[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "Tabs"
        Layout.fillWidth: true
        spacing: 6
        RowLayout {
            Layout.fillWidth: true
            Repeater {
                model: ["滚动栏首项", "滚动栏末项"]
                delegate: MD3EComponents.Button {
                    required property int index
                    required property string modelData
                    objectName: index === 0 ? "tabs-first" : "tabs-last"
                    Layout.fillWidth: true
                    text: modelData
                    size: "extraSmall"
                    variant: "tonal"
                    enabled: root.tabs.enabled
                    onClicked: root.tabs.jumpToEdge(index === 1)
                }
            }
        }
        Repeater {
            model: ["showBadge", "disableSecond", "enabled", "rtl"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "tabs-" + modelData
                Layout.fillWidth: true
                text: ["显示票夹徽标", "禁用第 2 项", "启用", "从右向左（RTL）"][index]
                checkable: true
                checked: root.tabs[modelData]
                onToggled: root.tabs[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "TextField"
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            model: ["showAffixes", "isError", "readOnly", "enabled", "rtl"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "textfield-" + modelData
                Layout.fillWidth: true
                text: ["显示预算前后缀", "显示错误状态", "只读", "启用", "从右向左（RTL）"][index]
                checkable: true
                checked: root.textField[modelData]
                onToggled: root.textField[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "Toolbar"
        Layout.fillWidth: true
        spacing: 6
        Text {
            text: "播放队列 · 工具栏"
            color: Theme.colors.onSurfaceVariant
            font.family: Typography.labelMedium.family
            font.pixelSize: Typography.labelMedium.pixelSize
        }
        Repeater {
            model: [
                { key: "direction", values: ["horizontal", "vertical", "docked"], labels: ["横向", "纵向", "停靠"] },
                { key: "variant", values: ["standard", "vibrant"], labels: ["标准", "鲜明"] },
                { key: "scrollMode", values: ["static", "collapse", "exit"], labels: ["固定", "滚动收起", "滚动出屏"] }
            ]
            delegate: RowLayout {
                id: options
                required property var modelData
                Layout.fillWidth: true
                spacing: 4
                Repeater {
                    model: options.modelData.values
                    delegate: MD3EComponents.Button {
                        required property string modelData
                        required property int index
                        objectName: "toolbar-" + modelData
                        Layout.fillWidth: true
                        visible: modelData !== "collapse" || root.toolbar.floating
                        text: options.modelData.labels[index]
                        size: "extraSmall"
                        variant: root.toolbar[options.modelData.key] === modelData ? "tonal" : "text"
                        onClicked: root.toolbar[options.modelData.key] = modelData
                    }
                }
            }
        }
        Repeater {
            model: ["expanded", "showFab", "enabled"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "toolbar-" + modelData
                Layout.fillWidth: true
                visible: root.toolbar.floating || modelData === "enabled"
                text: ["展开", "显示悬浮操作按钮", "启用全部示例"][index]
                size: "extraSmall"
                checkable: true
                checked: root.toolbar[modelData]
                onToggled: root.toolbar[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "AppBar"
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            model: ["small", "medium", "large", "search"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "appbar-" + modelData
                Layout.fillWidth: true
                text: ["小型应用栏", "中型灵活应用栏", "大型灵活应用栏", "带搜索的应用栏"][index]
                size: "extraSmall"
                variant: root.appBar.variant === modelData ? "tonal" : "text"
                onClicked: root.appBar.variant = modelData
            }
        }
        Repeater {
            model: ["centered", "subtitle", "rtl"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "appbar-" + modelData
                Layout.fillWidth: true
                visible: !root.appBar.withSearch || modelData === "rtl"
                text: ["标题居中", "显示副标题", "从右向左（RTL）"][index]
                size: "extraSmall"
                checkable: true
                checked: root.appBar[modelData]
                onToggled: root.appBar[modelData] = checked
            }
        }
        Text {
            text: root.appBar.withSearch ? "滚动行为 · 反向滚动即显示" : "滚动行为"
            color: Theme.colors.onSurfaceVariant
            font.family: Typography.labelMedium.family
            font.pixelSize: Typography.labelMedium.pixelSize
        }
        Repeater {
            model: ["pinned", "exitUntilCollapsed", "enterAlways"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "appbar-" + modelData
                Layout.fillWidth: true
                visible: !root.appBar.withSearch
                text: ["固定", "滚回顶部时展开", "反向滚动即展开"][index]
                size: "extraSmall"
                variant: root.appBar.scrollMode === modelData ? "tonal" : "text"
                onClicked: root.appBar.scrollMode = modelData
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "Search"
        Layout.fillWidth: true
        spacing: 6
        Text {
            text: "展开布局"
            color: Theme.colors.onSurfaceVariant
            font.family: Typography.labelMedium.family
            font.pixelSize: Typography.labelMedium.pixelSize
        }
        RowLayout {
            spacing: 4
            Repeater {
                model: ["auto", "fullScreen", "docked"]
                delegate: MD3EComponents.Button {
                    required property string modelData
                    required property int index
                    objectName: "search-" + modelData
                    text: ["自动", "全屏", "停靠"][index]
                    size: "extraSmall"
                    variant: root.search.layout === modelData ? "tonal" : "text"
                    onClicked: root.search.layout = modelData
                }
            }
        }
        Repeater {
            model: ["enabled", "rtl"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "search-" + modelData
                Layout.fillWidth: true
                text: ["启用", "从右向左（RTL）"][index]
                checkable: true
                checked: root.search[modelData]
                onToggled: root.search[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "ScrollField"
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            model: ["enabled", "compact", "rtl"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "scrollField-" + modelData
                Layout.fillWidth: true
                text: ["启用", "紧凑高度（120 dp）", "从右向左（RTL）"][index]
                checkable: true
                checked: root.scrollField[modelData]
                onToggled: root.scrollField[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "Switch"
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            model: ["checked", "sound", "vibrate", "enabled", "rtl"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "switch-" + modelData
                Layout.fillWidth: true
                text: ["允许通知", "提示音", "振动", "启用", "从右向左（RTL）"][index]
                checkable: true
                checked: root.switchSettings[modelData]
                onToggled: root.switchSettings[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "RadioButton"
        Layout.fillWidth: true
        spacing: 6
        Repeater {
            model: ["enabled", "disableSecond", "rtl"]
            delegate: MD3EComponents.Button {
                required property string modelData
                required property int index
                objectName: "radio-" + modelData
                Layout.fillWidth: true
                text: ["启用", "禁用第二项", "从右向左（RTL）"][index]
                checkable: true
                checked: root.radioButton[modelData]
                onToggled: root.radioButton[modelData] = checked
            }
        }
        MD3EComponents.Button {
            objectName: "radio-clear"
            Layout.fillWidth: true
            text: "清空排序选择"
            variant: "outlined"
            enabled: root.radioButton.enabled && root.radioButton.choice !== -1
            onClicked: root.radioButton.choice = -1
        }
    }

    ColumnLayout {
        visible: root.pageId === "CheckBox"
        Layout.fillWidth: true
        spacing: 6
        Flow {
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: [Qt.Unchecked, Qt.PartiallyChecked, Qt.Checked]
                delegate: MD3EComponents.Button {
                    required property int index
                    required property int modelData
                    objectName: "checkBox-state-" + index
                    text: ["未选", "半选", "选中"][index]
                    size: "extraSmall"
                    variant: root.checkBox.checkState === modelData ? "tonal" : "text"
                    onClicked: root.checkBox.checkState = modelData
                }
            }
        }
        Repeater {
            model: ["showLabel", "error", "enabled", "rtl"]
            delegate: MD3EComponents.Button {
                required property int index
                required property string modelData
                objectName: "checkBox-" + modelData
                Layout.fillWidth: true
                text: ["显示标签", "错误状态", "启用", "从右向左（RTL）"][index]
                checkable: true
                checked: root.checkBox[modelData]
                onToggled: root.checkBox[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "Carousel"
        Layout.fillWidth: true
        spacing: 6

        Flow {
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: ["multiBrowse", "uncontained", "uncontainedMultiAspectRatio",
                        "hero", "centerAlignedHero", "fullScreen"]
                delegate: MD3EComponents.Button {
                    required property string modelData
                    required property int index
                    objectName: "carousel-layout-" + modelData
                    text: ["多项浏览", "无边界", "多宽高比无边界", "主项", "居中主项", "全屏"][index]
                    size: "extraSmall"
                    variant: root.carousel.layout === modelData ? "tonal" : "text"
                    onClicked: root.carousel.layout = modelData
                }
            }
        }
        Repeater {
            model: [
                { key: "preferredItemWidth", label: "首选宽度", values: [180, 280, 360] },
                { key: "itemSpacing", label: "项目间距", values: [4, 8, 16] }
            ]
            delegate: RowLayout {
                id: dimension
                required property var modelData
                Layout.fillWidth: true
                spacing: 4
                Text {
                    Layout.fillWidth: true
                    text: dimension.modelData.label
                    color: Theme.colors.onSurfaceVariant
                    font.family: Typography.labelLarge.family
                    font.pixelSize: Typography.labelLarge.pixelSize
                }
                Repeater {
                    model: dimension.modelData.values
                    delegate: MD3EComponents.Button {
                        required property int modelData
                        readonly property string key: dimension.modelData.key
                        objectName: "carousel-" + key + "-" + modelData
                        text: String(modelData)
                        size: "extraSmall"
                        variant: root.carousel[key] === modelData ? "tonal" : "text"
                        onClicked: root.carousel[key] = modelData
                    }
                }
            }
        }
        Repeater {
            model: ["outlined", "reducedMotion", "userScrollEnabled", "disableSecond", "enabled", "rtl"]
            delegate: MD3EComponents.Button {
                required property int index
                required property string modelData
                objectName: "carousel-" + modelData
                Layout.fillWidth: true
                text: ["显示描边", "减少动效", "允许用户滚动", "禁用第二项", "启用", "从右向左（RTL）"][index]
                checkable: true
                checked: root.carousel[modelData]
                onToggled: root.carousel[modelData] = checked
            }
        }
    }

    ColumnLayout {
        visible: root.pageId === "Menu"
        Layout.fillWidth: true
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            Repeater {
                model: ["standard", "vibrant"]
                delegate: MD3EComponents.Button {
                    required property string modelData
                    objectName: "menu-variant-" + modelData
                    Layout.fillWidth: true
                    text: root.optionLabels[modelData] + "配色"
                    variant: root.menu.variant === modelData ? "tonal" : "text"
                    onClicked: root.menu.variant = modelData
                }
            }
        }
        MD3EComponents.Button {
            objectName: "menu-rtl"
            Layout.fillWidth: true
            text: "从右向左（RTL）"
            checkable: true
            checked: root.menu.rtl
            onToggled: root.menu.rtl = checked
        }
    }

    Text {
        visible: Theme.errorString.length > 0
        text: "错误：" + Theme.errorString
        color: Theme.colors.error
        font.family: Typography.bodySmall.family
        font.pixelSize: Typography.bodySmall.pixelSize
        wrapMode: Text.Wrap
        Layout.fillWidth: true
    }
}
