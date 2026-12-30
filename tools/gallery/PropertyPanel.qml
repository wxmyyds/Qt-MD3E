import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import MD3E.Theme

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

    // Settings live on ComponentPage; only the current page needs controls.
    Loader {
        objectName: "pageOptions"
        Layout.fillWidth: true
        visible: sourceComponent !== null
        sourceComponent: {
            switch (root.pageId) {
            case "StateLayer": return root.stateLayerOptions
            case "RippleEffect": return root.rippleEffectOptions
            case "Button": return root.buttonOptions
            case "IconButton": return root.iconButtonOptions
            case "ButtonGroup": return root.buttonGroupOptions
            case "SplitButton": return root.splitButtonOptions
            case "ExtendedFloatingActionButton":
            case "FloatingActionButtonMenu":
            case "FloatingActionButton": return root.floatingActionButtonOptions
            case "Tooltip": return root.tooltipOptions
            case "Badge": return root.badgeOptions
            case "Card": return root.cardOptions
            case "DatePicker": return root.datePickerOptions
            case "TimePicker": return root.timePickerOptions
            case "NavigationBar": return root.navigationBarOptions
            case "NavigationRail": return root.navigationRailOptions
            case "ProgressIndicator": return root.progressIndicatorOptions
            case "LoadingIndicator": return root.loadingIndicatorOptions
            case "List": return root.listOptions
            case "Divider": return root.dividerOptions
            case "Dialog": return root.dialogOptions
            case "Chip": return root.chipOptions
            case "Slider": return root.sliderOptions
            case "Snackbar": return root.snackbarOptions
            case "SideSheet": return root.sideSheetOptions
            case "BottomSheet": return root.bottomSheetOptions
            case "Tabs": return root.tabsOptions
            case "TextField": return root.textFieldOptions
            case "Toolbar": return root.toolbarOptions
            case "AppBar": return root.appBarOptions
            case "Search": return root.searchOptions
            case "ScrollField": return root.scrollFieldOptions
            case "Switch": return root.switchOptions
            case "RadioButton": return root.radioButtonOptions
            case "Checkbox": return root.checkboxOptions
            case "Carousel": return root.carouselOptions
            case "Menu": return root.menuOptions
            default: return null
            }
        }
    }

    readonly property Component stateLayerOptions: GridLayout {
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
            delegate: PanelOption {
                required property var modelData
                objectName: "state-" + modelData.key
                Layout.columnSpan: modelData.key === "disabled" ? 2 : 1
                Layout.fillWidth: true
                text: modelData.label
                checked: root.stateLayer[modelData.key]
                onClick: () => root.stateLayer[modelData.key] = !checked
            }
        }
    }

    readonly property Component rippleEffectOptions: ColumnLayout {
        spacing: 6

        Repeater {
            model: [
                { label: "四倍慢放", key: "slow" },
                { label: "限制在容器内", key: "bounded" },
                { label: "胶囊圆角", key: "round" },
                { label: "启用预览", key: "enabled" }
            ]
            delegate: PanelOption {
                required property var modelData
                objectName: "ripple-" + modelData.key
                Layout.fillWidth: true
                text: modelData.label
                checked: root.ripple[modelData.key]
                onClick: () => root.ripple[modelData.key] = !checked
            }
        }
    }

    readonly property Component buttonOptions: ColumnLayout {
        spacing: 6

        PanelOption {
            objectName: "toggleMode"
            Layout.fillWidth: true
            text: root.button.variant === "text" ? "文字样式不支持切换" : "切换按钮"
            enabled: root.button.variant !== "text"
            checked: root.button.toggle
            onClick: () => root.button.toggle = !checked
        }
        PanelOption {
            objectName: "squareMode"
            Layout.fillWidth: true
            text: "方形外观"
            checked: root.button.shape === "square"
            onClick: () => root.button.shape = !checked ? "square" : "round"
        }
        PanelOption {
            objectName: "leadingIcon"
            Layout.fillWidth: true
            text: "前置图标"
            checked: root.button.withIcon
            onClick: () => root.button.withIcon = !checked
        }
        PanelOption {
            objectName: "enablePreview"
            Layout.fillWidth: true
            text: "启用预览"
            checked: root.button.enabled
            onClick: () => root.button.enabled = !checked
        }
    }

    readonly property Component iconButtonOptions: ColumnLayout {
        spacing: 6

        PanelOption {
            objectName: "iconToggleMode"
            Layout.fillWidth: true
            text: "切换按钮"
            checked: root.iconButton.toggle
            onClick: () => root.iconButton.toggle = !checked
        }
        PanelOption {
            objectName: "iconSquareMode"
            Layout.fillWidth: true
            text: "方形外观"
            checked: root.iconButton.shape === "square"
            onClick: () => root.iconButton.shape = !checked ? "square" : "round"
        }
        PanelOption {
            objectName: "iconEnablePreview"
            Layout.fillWidth: true
            text: "启用预览"
            checked: root.iconButton.enabled
            onClick: () => root.iconButton.enabled = !checked
        }
        RowLayout {
            Layout.fillWidth: true
            Repeater {
                model: root.iconButton.actions
                delegate: PanelOption {
                    required property var modelData
                    required property int index
                    objectName: "action-" + modelData.icon
                    Layout.fillWidth: true
                    text: modelData.label
                    checked: root.iconButton.actionIndex === index
                    onClick: () => root.iconButton.actionIndex = index
                }
            }
        }
    }

    readonly property Component buttonGroupOptions: ColumnLayout {
        spacing: 6

        Text {
            text: "按钮组"
            color: Theme.colors.onSurface
            font.family: Typography.titleSmall.family
            font.pixelSize: Typography.titleSmall.pixelSize
        }
        Repeater {
            model: ["extraSmall", "small", "medium", "large", "extraLarge"]
            delegate: PanelOption {
                required property string modelData
                objectName: "group-size-" + modelData
                Layout.fillWidth: true
                text: "尺寸 · " + root.optionLabels[modelData]
                checked: root.buttonGroup.size === modelData
                onClick: () => root.buttonGroup.size = modelData
            }
        }
        Repeater {
            model: ["round", "square"]
            delegate: PanelOption {
                required property string modelData
                objectName: "group-shape-" + modelData
                Layout.fillWidth: true
                text: "外形 · " + root.optionLabels[modelData]
                checked: root.buttonGroup.shape === modelData
                onClick: () => root.buttonGroup.shape = modelData
            }
        }
        Repeater {
            model: ["default", "single", "multiple"]
            delegate: PanelOption {
                required property string modelData
                objectName: "group-selection-" + modelData
                Layout.fillWidth: true
                text: modelData === "default" ? "默认 · 标准组独立 / 连接组单选" : "选择 · " + root.optionLabels[modelData]
                checked: root.buttonGroup.selectionMode === modelData
                onClick: () => root.buttonGroup.selectionMode = modelData
            }
        }
        Repeater {
            model: [
                { label: "必须保留选择", key: "selectionRequired" },
                { label: "从右向左（RTL）", key: "mirrored" },
                { label: "启用按钮组", key: "enabled" }
            ]
            delegate: PanelOption {
                required property var modelData
                objectName: "group-" + modelData.key
                Layout.fillWidth: true
                text: modelData.label
                checked: root.buttonGroup[modelData.key]
                onClick: () => root.buttonGroup[modelData.key] = !checked
            }
        }
    }

    readonly property Component splitButtonOptions: ColumnLayout {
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
                        delegate: PanelOption {
                            required property string modelData
                            required property int index
                            objectName: "split-" + section.modelData.key + "-" + modelData
                            text: section.modelData.labels ? section.modelData.labels[index] : root.optionLabels[modelData]
                            checked: root.splitButton[section.modelData.key] === modelData
                            onClick: () => root.splitButton[section.modelData.key] = modelData
                        }
                    }
                }
            }
        }
        Repeater {
            model: ["rtl", "enabled"]
            delegate: PanelOption {
                required property string modelData
                objectName: "split-" + modelData
                Layout.fillWidth: true
                text: modelData === "rtl" ? "从右向左（RTL）" : "启用拆分按钮"
                checked: root.splitButton[modelData]
                onClick: () => root.splitButton[modelData] = !checked
            }
        }
    }

    readonly property Component floatingActionButtonOptions: ColumnLayout {
        id: fabPanel
        readonly property bool extended: root.pageId === "ExtendedFloatingActionButton"
        readonly property bool menu: root.pageId === "FloatingActionButtonMenu"
        readonly property QtObject settings: menu ? root.fabMenu : extended ? root.extendedFab : root.floatingActionButton
        spacing: 6

        Repeater {
            model: fabPanel.menu ? 5 : 0
            delegate: PanelOption {
                required property int index
                Layout.fillWidth: true
                objectName: "fabMenu-count-" + (index + 2)
                text: "操作数量 · " + (index + 2)
                checked: root.fabMenu.count === index + 2
                onClick: () => root.fabMenu.count = index + 2
            }
        }
        Repeater {
            model: fabPanel.menu ? [{key: "disableSecond", label: "禁用第二项", menu: true},
                                    {key: "rtl", label: "从右向左", menu: true}]
                : fabPanel.extended ? [{key: "withIcon", label: "显示图标"}, {key: "rtl", label: "从右向左"}] : []
            delegate: PanelOption {
                required property var modelData
                Layout.fillWidth: true
                readonly property QtObject options: modelData.menu ? root.fabMenu : root.extendedFab
                objectName: (modelData.menu ? "fabMenu-" : "extendedFab-") + modelData.key
                text: modelData.label
                checked: options[modelData.key]
                onClick: () => options[modelData.key] = !checked
            }
        }
        Repeater {
            model: fabPanel.extended ? ["baseline", "small", "medium", "large"] : ["fab", "medium", "large"]
            delegate: PanelOption {
                required property string modelData
                Layout.fillWidth: true
                objectName: "fab-size-" + modelData
                text: "尺寸 · " + root.optionLabels[modelData]
                checked: fabPanel.settings.size === modelData
                onClick: () => fabPanel.settings.size = modelData
            }
        }
        Repeater {
            model: ["primaryContainer", "secondaryContainer", "tertiaryContainer", "primary", "secondary", "tertiary"]
            delegate: PanelOption {
                required property string modelData
                Layout.fillWidth: true
                objectName: "fab-variant-" + modelData
                text: "配色 · " + root.optionLabels[modelData]
                checked: fabPanel.settings.variant === modelData
                onClick: () => fabPanel.settings.variant = modelData
            }
        }
        PanelOption {
            objectName: "fab-enablePreview"
            Layout.fillWidth: true
            text: "启用 FAB"
            checked: fabPanel.settings.enabled
            onClick: () => fabPanel.settings.enabled = !checked
        }
    }

    readonly property Component tooltipOptions: ColumnLayout {
        spacing: 6

        PanelOption {
            objectName: "tooltipHeadlineToggle"
            Layout.fillWidth: true
            text: "显示丰富工具提示的标题"
            checked: root.tooltip.showHeadline
            onClick: () => root.tooltip.showHeadline = !checked
        }
        Repeater {
            model: 3
            delegate: PanelOption {
                required property int index
                objectName: "tooltipActions-" + index
                Layout.fillWidth: true
                text: "文字操作 · " + index
                checked: root.tooltip.actions === index
                onClick: () => root.tooltip.actions = index
            }
        }
    }

    readonly property Component badgeOptions: ColumnLayout {
        spacing: 6

        PanelOption {
            objectName: "badgeShown"
            Layout.fillWidth: true
            text: "显示徽标"
            enabled: root.badge.value !== 0
            checked: root.badge.shown
            onClick: () => root.badge.shown = !checked
        }
        PanelOption {
            objectName: "badgeMirror"
            Layout.fillWidth: true
            text: "从右向左（RTL）"
            checked: root.badge.rtl
            onClick: () => root.badge.rtl = !checked
        }
    }

    readonly property Component cardOptions: ColumnLayout {
        spacing: 6

        Flow {
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: ["filled", "elevated", "outlined"]
                delegate: PanelOption {
                    required property string modelData
                    objectName: "card-variant-" + modelData
                    text: root.optionLabels[modelData] + "卡片"
                    checked: root.card.variant === modelData
                    onClick: () => root.card.variant = modelData
                }
            }
        }
        Repeater {
            model: ["clickable", "dragged", "enabled", "rtl"]
            delegate: PanelOption {
                required property int index
                required property string modelData
                objectName: "card-" + modelData
                Layout.fillWidth: true
                text: ["整卡点击", "预览拖动状态", "启用", "从右向左（RTL）"][index]
                checked: root.card[modelData]
                onClick: () => root.card[modelData] = !checked
            }
        }
    }

    readonly property Component datePickerOptions: ColumnLayout {
        spacing: 6
        Flow {
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: ["docked", "modal", "input"]
                delegate: PanelOption {
                    required property string modelData
                    required property int index
                    objectName: "date-" + modelData
                    text: ["停靠式日期选择器", "模态日期选择器", "模态日期输入框"][index]
                    checked: root.datePicker.variant === modelData
                    onClick: () => root.datePicker.variant = modelData
                }
            }
        }
        Repeater {
            model: ["range", "bounded", "english", "rtl", "enabled"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "date-" + modelData
                Layout.fillWidth: true
                visible: modelData !== "range" || root.datePicker.variant !== "docked"
                text: ["选择日期范围", "限制在本年", "美国日期格式", "从右向左（RTL）", "启用"][index]
                checked: root.datePicker[modelData]
                onClick: () => root.datePicker[modelData] = !checked
            }
        }
    }

    readonly property Component timePickerOptions: ColumnLayout {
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
                    delegate: PanelOption {
                        required property string modelData
                        required property int index
                        objectName: "time-" + modelData
                        text: timeChoice.isVariant ? ["滚轮时间选择器", "输入式时间选择器", "表盘时间选择器"][index] : ["自动", "12 小时", "24 小时"][index]
                        checked: root.timePicker[timeChoice.modelData] === modelData
                        onClick: () => root.timePicker[timeChoice.modelData] = modelData
                    }
                }
            }
        }
        Repeater {
            model: ["modal", "english", "rtl", "enabled"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "time-" + modelData
                Layout.fillWidth: true
                visible: modelData !== "modal" || root.timePicker.variant !== "dial"
                text: ["模态对话框", "美国时间格式", "从右向左（RTL）", "启用"][index]
                checked: root.timePicker[modelData]
                onClick: () => root.timePicker[modelData] = !checked
            }
        }
    }

    readonly property Component navigationBarOptions: ColumnLayout {
        spacing: 6
        RowLayout {
            Layout.fillWidth: true
            Repeater {
                model: [["vertical", "垂直导航项"], ["horizontal", "水平导航项"]]
                delegate: PanelOption {
                    required property var modelData
                    objectName: "navbar-orientation-" + modelData[0]
                    Layout.fillWidth: true
                    text: modelData[1]
                    checked: root.navigationBar.itemOrientation === modelData[0]
                    onClick: () => root.navigationBar.itemOrientation = modelData[0]
                }
            }
        }
        Flow {
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: [["auto", "自动排布"], ["equalWeight", "等宽平分"], ["centered", "居中聚合"]]
                delegate: PanelOption {
                    required property var modelData
                    objectName: "navbar-arrangement-" + modelData[0]
                    text: modelData[1]
                    checked: root.navigationBar.arrangement === modelData[0]
                    onClick: () => root.navigationBar.arrangement = modelData[0]
                }
            }
        }
        Flow {
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: root.navigationBar.itemOrientation === "horizontal" ? [3, 4, 5, 6] : [3, 4, 5]
                delegate: PanelOption {
                    required property int modelData
                    objectName: "navbar-count-" + modelData
                    text: modelData + " 项"
                    checked: root.navigationBar.destinationCount === modelData
                    onClick: () => root.navigationBar.destinationCount = modelData
                }
            }
        }
        Flow {
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: [[1.0, "100% 字号"], [1.5, "150% 字号"], [2.0, "200% 字号"]]
                delegate: PanelOption {
                    required property var modelData
                    required property int index
                    objectName: "navbar-scale-" + index
                    text: modelData[1]
                    checked: Math.abs(root.navigationBar.textScale - modelData[0]) < 0.01
                    onClick: () => root.navigationBar.textScale = modelData[0]
                }
            }
        }
        Repeater {
            model: ["showBadges", "showFab", "disableThird", "enabled", "rtl"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "navbar-" + modelData
                Layout.fillWidth: true
                text: ["显示徽标（圆点与数字）", "显示上方右对齐 FAB", "禁用第 3 个目的地", "启用", "从右向左（RTL）"][index]
                checked: root.navigationBar[modelData]
                onClick: () => root.navigationBar[modelData] = !checked
            }
        }
    }

    readonly property Component navigationRailOptions: ColumnLayout {
        spacing: 6
        PanelOption {
            objectName: "navrail-expanded"
            Layout.fillWidth: true
            text: root.navigationRail.expanded ? "收起导航轨" : "展开导航轨"
            onClick: () => root.navigationRail.toggle()
        }
        Flow {
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: [1, 1.5, 2]
                delegate: PanelOption {
                    required property real modelData
                    required property int index
                    objectName: "navrail-scale-" + index
                    text: (modelData * 100) + "% 字号"
                    checked: root.navigationRail.textScale === modelData
                    onClick: () => root.navigationRail.textScale = modelData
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
            delegate: PanelOption {
                required property var modelData
                objectName: "navrail-" + modelData[0]
                // Apply a restored disabled state after the delegate's initial bindings.
                Binding on enabled { value: modelData[0] !== "narrow" || !root.navigationRail.modal }
                Layout.fillWidth: true
                text: modelData[1]
                checked: root.navigationRail[modelData[0]]
                onClick: () => {
                    if (modelData[0] === "modal" && root.navigationRail.expanded)
                        root.navigationRail.toggle();
                    root.navigationRail[modelData[0]] = !checked;
                }
            }
        }
    }

    readonly property Component progressIndicatorOptions: ColumnLayout {
        spacing: 6
        RowLayout {
            Layout.fillWidth: true
            Repeater {
                model: [["linear", "线性"], ["circular", "圆形"]]
                delegate: PanelOption {
                    required property var modelData
                    objectName: "progress-variant-" + modelData[0]
                    Layout.fillWidth: true
                    text: modelData[1]
                    checked: root.progressIndicator.variant === modelData[0]
                    onClick: () => root.progressIndicator.variant = modelData[0]
                }
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Repeater {
                model: [[false, "平直"], [true, "波浪"]]
                delegate: PanelOption {
                    required property var modelData
                    objectName: modelData[0] ? "progress-wavy" : "progress-flat"
                    Layout.fillWidth: true
                    text: modelData[1]
                    checked: root.progressIndicator.wavy === modelData[0]
                    onClick: () => root.progressIndicator.wavy = modelData[0]
                }
            }
        }
        Flow {
            visible: root.progressIndicator.variant === "circular"
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: ["紧凑", "默认", "大尺寸"]
                delegate: PanelOption {
                    required property string modelData
                    required property int index
                    objectName: "progress-size-" + index
                    text: modelData
                    checked: root.progressIndicator.sizeIndex === index
                    onClick: () => root.progressIndicator.sizeIndex = index
                }
            }
        }
        Repeater {
            model: ["indeterminate", "thick", "trackVisible", "stopIndicatorVisible", "running", "delayed", "rtl"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "progress-" + modelData
                Layout.fillWidth: true
                visible: (modelData !== "stopIndicatorVisible" || (root.progressIndicator.variant === "linear" && !root.progressIndicator.indeterminate))
                    && ((modelData !== "running" && modelData !== "delayed") || root.progressIndicator.indeterminate)
                text: ["不确定模式（Indeterminate）", "加粗线宽示例（8 dp）", "显示背景轨道", "显示末端停止点", "运行中", "延迟 200 ms 显示", "从右向左（RTL）"][index]
                checked: root.progressIndicator[modelData]
                onClick: () => root.progressIndicator[modelData] = !checked
            }
        }
    }

    readonly property Component loadingIndicatorOptions: ColumnLayout {
        spacing: 6
        RowLayout {
            Layout.fillWidth: true
            Repeater {
                model: [false, true]
                delegate: PanelOption {
                    required property bool modelData
                    objectName: modelData ? "loading-contained" : "loading-default"
                    Layout.fillWidth: true
                    text: modelData ? "带容器" : "默认"
                    checked: root.loadingIndicator.contained === modelData
                    onClick: () => root.loadingIndicator.contained = modelData
                }
            }
        }
        Flow {
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: ["24 dp", "48 dp", "96 dp", "144 dp"]
                delegate: PanelOption {
                    required property string modelData
                    required property int index
                    objectName: "loading-size-" + index
                    text: modelData
                    checked: root.loadingIndicator.sizeIndex === index
                    onClick: () => root.loadingIndicator.sizeIndex = index
                }
            }
        }
        Repeater {
            model: ["determinate", "running", "delayed", "rtl"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "loading-" + modelData
                Layout.fillWidth: true
                visible: (modelData !== "running" && modelData !== "delayed") || !root.loadingIndicator.determinate
                text: ["进度驱动（0–100%）", "运行中", "延迟 200 ms 显示", "从右向左（RTL）"][index]
                checked: root.loadingIndicator[modelData]
                onClick: () => root.loadingIndicator[modelData] = !checked
            }
        }
    }

    readonly property Component listOptions: ColumnLayout {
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
                    delegate: PanelOption {
                        required property string modelData
                        required property int index
                        objectName: "list-" + modelData
                        text: listOptions.style ? ["标准", "分段"][index]
                            : ["单操作", "多操作", "单选", "多选", "只读"][index]
                        checked: root.listSettings[listOptions.modelData] === modelData
                        onClick: () => root.listSettings[listOptions.modelData] = modelData
                    }
                }
            }
        }
        Repeater {
            model: ["expandable", "dividers", "disabled", "dragged", "rtl", "longList"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "list-" + modelData
                Layout.fillWidth: true
                visible: (modelData !== "expandable" || root.listSettings.selectionMode === "singleAction")
                    && (modelData !== "dividers" || root.listSettings.variant === "standard")
                text: ["允许展开首项", "显示分隔线", "禁用第三项", "第二项拖动状态", "从右向左（RTL）", "长列表"][index]
                checked: root.listSettings[modelData]
                onClick: () => root.listSettings[modelData] = !checked
            }
        }
    }

    readonly property Component dividerOptions: ColumnLayout {
        spacing: 6
        Repeater {
            model: ["vertical", "startInset", "endInset", "thick", "accent", "rtl"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "divider-" + modelData
                Layout.fillWidth: true
                text: ["垂直分隔线", root.divider.vertical ? "顶部缩进" : "起始端缩进",
                       root.divider.vertical ? "底部缩进" : "末端缩进", "线厚 2 dp", "使用主色", "从右向左（RTL）"][index]
                checked: root.divider[modelData]
                onClick: () => root.divider[modelData] = !checked
            }
        }
    }

    readonly property Component dialogOptions: ColumnLayout {
        spacing: 6
        RowLayout {
            Layout.fillWidth: true
            Repeater {
                model: ["basic", "fullScreen"]
                delegate: PanelOption {
                    required property string modelData
                    objectName: "dialog-" + modelData
                    Layout.fillWidth: true
                    text: modelData === "basic" ? "基本对话框" : "全屏对话框"
                    checked: root.dialog.variant === modelData
                    onClick: () => root.dialog.variant = modelData
                }
            }
        }
        Repeater {
            model: ["alert", "withIcon", "confirmOnly", "longActions", "longContent",
                    "dismissOnClickOutside", "confirmEnabled", "rtl"]
            delegate: PanelOption {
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
                checked: root.dialog[modelData]
                onClick: () => root.dialog[modelData] = !checked
            }
        }
    }

    readonly property Component chipOptions: ColumnLayout {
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
                    delegate: PanelOption {
                        required property string modelData
                        required property int index
                        objectName: "chip-" + modelData
                        text: chipChoice.modelData === "variant" ? ["筛选标签", "输入标签"][index] : ["无", "菜单", "移除"][index]
                        checked: root.chip[chipChoice.modelData] === modelData
                        onClick: () => root.chip[chipChoice.modelData] = modelData
                    }
                }
            }
        }
        Repeater {
            model: ["checked", "withIcon", "avatar", "showCheckmark", "elevated", "compactMenu", "dragged", "enabled", "rtl", "single"]
            delegate: PanelOption {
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
                checked: root.chip[modelData]
                onClick: () => root.chip[modelData] = !checked
            }
        }
    }

    readonly property Component sliderOptions: ColumnLayout {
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
                delegate: PanelOption {
                    required property string modelData
                    objectName: "slider-size-" + modelData
                    text: root.optionLabels[modelData]
                    checked: root.slider.size === modelData
                    onClick: () => root.slider.size = modelData
                }
            }
        }
        Repeater {
            model: ["discrete", "showValueIndicator", "showStopIndicator", "insetIcon", "enabled", "rtl"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "slider-" + modelData
                Layout.fillWidth: true
                text: ["步进刻度", "数值气泡", "终点止点", "内嵌图标（M/L/XL）", "启用", "从右向左（RTL）"][index]
                checked: root.slider[modelData]
                onClick: () => root.slider[modelData] = !checked
            }
        }
    }

    readonly property Component snackbarOptions: ColumnLayout {
        spacing: 6

        Repeater {
            model: ["none", "undo", "long"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "snackbar-action-" + modelData
                Layout.fillWidth: true
                text: ["无操作", "撤销", "长操作另起一行"][index]
                checked: root.snackbar.action === modelData
                enabled: !root.snackbar.busy
                onClick: () => root.snackbar.action = modelData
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
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "snackbar-" + modelData
                Layout.fillWidth: true
                text: ["双行消息", "显示关闭按钮", "从右向左（RTL）"][index]
                checked: root.snackbar[modelData]
                onClick: () => root.snackbar[modelData] = !checked
            }
        }
    }

    readonly property Component sideSheetOptions: ColumnLayout {
        spacing: 6
        Repeater {
            model: ["auto", "standard", "modal"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "sidesheet-" + modelData
                Layout.fillWidth: true
                text: ["自动适配", "标准侧边面板", "模态侧边面板"][index]
                checked: root.sideSheet.variant === modelData
                onClick: () => root.sideSheet.variant = modelData
            }
        }
        Repeater {
            model: ["detached", "rtl", "withBack", "longContent", "showDivider"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "sidesheet-" + modelData
                Layout.fillWidth: true
                text: ["悬离边缘", "从右向左（RTL）", "子页与返回按钮", "长内容", "分隔线"][index]
                checked: root.sideSheet[modelData]
                onClick: () => root.sideSheet[modelData] = !checked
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
                delegate: PanelOption {
                    required property int modelData
                    objectName: "sidesheet-width-" + modelData
                    Layout.fillWidth: true
                    text: String(modelData)
                    checked: root.sideSheet.sheetWidth === modelData
                    onClick: () => root.sideSheet.sheetWidth = modelData
                }
            }
        }
    }

    readonly property Component bottomSheetOptions: ColumnLayout {
        spacing: 6
        Repeater {
            model: ["standard", "modal"]
            delegate: PanelOption {
                required property string modelData
                objectName: "bottomsheet-" + modelData
                Layout.fillWidth: true
                text: modelData === "standard" ? "标准底部面板" : "模态底部面板"
                checked: root.bottomSheet.variant === modelData
                onClick: () => root.bottomSheet.variant = modelData
            }
        }
        Repeater {
            model: ["longContent", "withHandle", "gesturesEnabled", "rtl"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "bottomsheet-" + modelData
                Layout.fillWidth: true
                text: ["长内容", "显示拖动手柄", "启用拖动手势", "从右向左（RTL）"][index]
                checked: root.bottomSheet[modelData]
                onClick: () => root.bottomSheet[modelData] = !checked
            }
        }
    }

    readonly property Component tabsOptions: ColumnLayout {
        spacing: 6
        RowLayout {
            Layout.fillWidth: true
            Repeater {
                model: ["滚动栏首项", "滚动栏末项"]
                delegate: PanelOption {
                    required property int index
                    required property string modelData
                    objectName: index === 0 ? "tabs-first" : "tabs-last"
                    Layout.fillWidth: true
                    text: modelData
                    Accessible.checkable: false
                    enabled: root.tabs.enabled
                    onClick: () => root.tabs.jumpToEdge(index === 1)
                }
            }
        }
        Repeater {
            model: ["showBadge", "disableSecond", "enabled", "rtl"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "tabs-" + modelData
                Layout.fillWidth: true
                text: ["显示票夹徽标", "禁用第 2 项", "启用", "从右向左（RTL）"][index]
                checked: root.tabs[modelData]
                onClick: () => root.tabs[modelData] = !checked
            }
        }
    }

    readonly property Component textFieldOptions: ColumnLayout {
        spacing: 6
        Repeater {
            model: ["showAffixes", "isError", "readOnly", "enabled", "rtl"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "textfield-" + modelData
                Layout.fillWidth: true
                text: ["显示预算前后缀", "显示错误状态", "只读", "启用", "从右向左（RTL）"][index]
                checked: root.textField[modelData]
                onClick: () => root.textField[modelData] = !checked
            }
        }
    }

    readonly property Component toolbarOptions: ColumnLayout {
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
                    delegate: PanelOption {
                        required property string modelData
                        required property int index
                        objectName: "toolbar-" + modelData
                        Layout.fillWidth: true
                        visible: modelData !== "collapse" || root.toolbar.floating
                        text: options.modelData.labels[index]
                        checked: root.toolbar[options.modelData.key] === modelData
                        onClick: () => root.toolbar[options.modelData.key] = modelData
                    }
                }
            }
        }
        Repeater {
            model: ["expanded", "showFab", "enabled"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "toolbar-" + modelData
                Layout.fillWidth: true
                visible: root.toolbar.floating || modelData === "enabled"
                text: ["展开", "显示悬浮操作按钮", "启用全部示例"][index]
                checked: root.toolbar[modelData]
                onClick: () => root.toolbar[modelData] = !checked
            }
        }
    }

    readonly property Component appBarOptions: ColumnLayout {
        spacing: 6
        Repeater {
            model: ["small", "medium", "large", "search"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "appbar-" + modelData
                Layout.fillWidth: true
                text: ["小型应用栏", "中型灵活应用栏", "大型灵活应用栏", "带搜索的应用栏"][index]
                checked: root.appBar.variant === modelData
                onClick: () => root.appBar.variant = modelData
            }
        }
        RowLayout {
            visible: root.appBar.withSearch
            Layout.fillWidth: true
            Repeater {
                model: [Qt.AlignLeft, Qt.AlignHCenter, Qt.AlignRight]
                delegate: PanelOption {
                    required property int index
                    required property int modelData
                    objectName: "appbar-align-" + index
                    Layout.fillWidth: true
                    text: ["起始", "居中", "末端"][index]
                    checked: root.appBar.searchAlignment === modelData
                    onClick: () => root.appBar.searchAlignment = modelData
                }
            }
        }
        PanelOption {
            visible: root.appBar.withSearch
            objectName: "appbar-adaptiveWidth"
            Layout.fillWidth: true
            text: "自适应搜索框宽度"
            checked: root.appBar.adaptiveWidth
            onClick: () => root.appBar.adaptiveWidth = !checked
        }
        Repeater {
            model: ["centered", "subtitle", "rtl"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "appbar-" + modelData
                Layout.fillWidth: true
                visible: !root.appBar.withSearch || modelData === "rtl"
                text: ["标题居中", "显示副标题", "从右向左（RTL）"][index]
                checked: root.appBar[modelData]
                onClick: () => root.appBar[modelData] = !checked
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
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "appbar-" + modelData
                Layout.fillWidth: true
                visible: !root.appBar.withSearch
                text: ["固定", "滚回顶部时展开", "反向滚动即展开"][index]
                checked: root.appBar.scrollMode === modelData
                onClick: () => root.appBar.scrollMode = modelData
            }
        }
    }

    readonly property Component searchOptions: ColumnLayout {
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
                delegate: PanelOption {
                    required property string modelData
                    required property int index
                    objectName: "search-" + modelData
                    text: ["自动", "全屏", "停靠"][index]
                    checked: root.search.layout === modelData
                    onClick: () => root.search.layout = modelData
                }
            }
        }
        Repeater {
            model: ["enabled", "rtl"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "search-" + modelData
                Layout.fillWidth: true
                text: ["启用", "从右向左（RTL）"][index]
                checked: root.search[modelData]
                onClick: () => root.search[modelData] = !checked
            }
        }
    }

    readonly property Component scrollFieldOptions: ColumnLayout {
        spacing: 6
        Repeater {
            model: ["enabled", "compact", "rtl"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "scrollField-" + modelData
                Layout.fillWidth: true
                text: ["启用", "紧凑高度（120 dp）", "从右向左（RTL）"][index]
                checked: root.scrollField[modelData]
                onClick: () => root.scrollField[modelData] = !checked
            }
        }
    }

    readonly property Component switchOptions: ColumnLayout {
        spacing: 6
        Repeater {
            model: ["checked", "sound", "vibrate", "enabled", "rtl"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "switch-" + modelData
                Layout.fillWidth: true
                text: ["允许通知", "提示音", "振动", "启用", "从右向左（RTL）"][index]
                checked: root.switchSettings[modelData]
                onClick: () => root.switchSettings[modelData] = !checked
            }
        }
    }

    readonly property Component radioButtonOptions: ColumnLayout {
        spacing: 6
        Repeater {
            model: ["enabled", "disableSecond", "rtl"]
            delegate: PanelOption {
                required property string modelData
                required property int index
                objectName: "radio-" + modelData
                Layout.fillWidth: true
                text: ["启用", "禁用第二项", "从右向左（RTL）"][index]
                checked: root.radioButton[modelData]
                onClick: () => root.radioButton[modelData] = !checked
            }
        }
        PanelOption {
            objectName: "radio-clear"
            Layout.fillWidth: true
            text: "清空排序选择"
            Accessible.checkable: false
            enabled: root.radioButton.enabled && root.radioButton.choice !== -1
            onClick: () => root.radioButton.choice = -1
        }
    }

    readonly property Component checkboxOptions: ColumnLayout {
        spacing: 6
        Flow {
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: [Qt.Unchecked, Qt.PartiallyChecked, Qt.Checked]
                delegate: PanelOption {
                    required property int index
                    required property int modelData
                    objectName: "checkBox-state-" + index
                    text: ["未选", "半选", "选中"][index]
                    checked: root.checkBox.checkState === modelData
                    onClick: () => root.checkBox.checkState = modelData
                }
            }
        }
        Repeater {
            model: ["showLabel", "error", "enabled", "rtl"]
            delegate: PanelOption {
                required property int index
                required property string modelData
                objectName: "checkBox-" + modelData
                Layout.fillWidth: true
                text: ["显示标签", "错误状态", "启用", "从右向左（RTL）"][index]
                checked: root.checkBox[modelData]
                onClick: () => root.checkBox[modelData] = !checked
            }
        }
    }

    readonly property Component carouselOptions: ColumnLayout {
        spacing: 6

        Flow {
            Layout.fillWidth: true
            spacing: 4
            Repeater {
                model: ["multiBrowse", "uncontained", "uncontainedMultiAspectRatio",
                        "hero", "centerAlignedHero", "fullScreen"]
                delegate: PanelOption {
                    required property string modelData
                    required property int index
                    objectName: "carousel-layout-" + modelData
                    text: ["多项浏览", "无边界", "多宽高比无边界", "主项", "居中主项", "全屏"][index]
                    checked: root.carousel.layout === modelData
                    onClick: () => root.carousel.layout = modelData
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
                    delegate: PanelOption {
                        required property int modelData
                        readonly property string key: dimension.modelData.key
                        objectName: "carousel-" + key + "-" + modelData
                        text: String(modelData)
                        checked: root.carousel[key] === modelData
                        onClick: () => root.carousel[key] = modelData
                    }
                }
            }
        }
        Repeater {
            model: ["outlined", "reducedMotion", "userScrollEnabled", "disableSecond", "enabled", "rtl"]
            delegate: PanelOption {
                required property int index
                required property string modelData
                objectName: "carousel-" + modelData
                Layout.fillWidth: true
                text: ["显示描边", "减少动效", "允许用户滚动", "禁用第二项", "启用", "从右向左（RTL）"][index]
                checked: root.carousel[modelData]
                onClick: () => root.carousel[modelData] = !checked
            }
        }
    }

    readonly property Component menuOptions: ColumnLayout {
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            Repeater {
                model: ["standard", "vibrant"]
                delegate: PanelOption {
                    required property string modelData
                    objectName: "menu-variant-" + modelData
                    Layout.fillWidth: true
                    text: root.optionLabels[modelData] + "配色"
                    checked: root.menu.variant === modelData
                    onClick: () => root.menu.variant = modelData
                }
            }
        }
        PanelOption {
            objectName: "menu-rtl"
            Layout.fillWidth: true
            text: "从右向左（RTL）"
            checked: root.menu.rtl
            onClick: () => root.menu.rtl = !checked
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
