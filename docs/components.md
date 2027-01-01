# 组件总览

[返回首页](../README.md) · [Gallery 预览](gallery.md) · [主题与颜色角色](ARCHITECTURE.md#颜色角色) · [截图生成说明](#截图生成与核对)

使用 `import MD3E.Components as M` 导入。第一列链接到用法说明，第二列列出相关的公开类型；Carousel、Chip、Dialog、Divider、List、Menu、ProgressIndicator、SplitButton 和 Tooltip 是文档分组名，示例使用表中的具体 QML 类型。

截图由真实组件渲染，**左侧浅色，右侧深色**。下图展示五种按钮样式及禁用状态，表中链接可打开各变体的原尺寸 PNG。

![五种按钮样式与禁用状态的浅色、深色外观](screenshots/Button/Variants.png)

## 按钮与悬浮操作

| 用法 | 相关类型 | 效果截图 |
| --- | --- | --- |
| [Button](components/Button.md)：单次操作 | [ElevatedButton](components/ElevatedButton.md)、[FilledTonalButton](components/FilledTonalButton.md)、[OutlinedButton](components/OutlinedButton.md)、[TextButton](components/TextButton.md) | [配色](screenshots/Button/Variants.png) · [五档尺寸](screenshots/Button/Sizes.png) |
| [ToggleButton](components/ToggleButton.md)：外部管理选中状态 | [ElevatedToggleButton](components/ElevatedToggleButton.md)、[FilledTonalToggleButton](components/FilledTonalToggleButton.md)、[OutlinedToggleButton](components/OutlinedToggleButton.md) | [选中前后](screenshots/Button/Toggle.png) |
| [IconButton](components/IconButton.md)：紧凑的图标操作 | [FilledIconButton](components/FilledIconButton.md)、[FilledTonalIconButton](components/FilledTonalIconButton.md)、[OutlinedIconButton](components/OutlinedIconButton.md) | [普通与切换](screenshots/IconButton/Variants.png) · [尺寸与宽度](screenshots/IconButton/Sizes.png) |
| [IconToggleButton](components/IconToggleButton.md)：收藏、静音等持续状态 | [FilledIconToggleButton](components/FilledIconToggleButton.md)、[FilledTonalIconToggleButton](components/FilledTonalIconToggleButton.md)、[OutlinedIconToggleButton](components/OutlinedIconToggleButton.md) | [四种配色](screenshots/IconButton/Variants.png) |
| [ButtonGroup](components/ButtonGroup.md)：标准、连接和溢出布局 | [ButtonGroupDefaults](components/ButtonGroupDefaults.md)、[ButtonGroupMenuState](components/ButtonGroupMenuState.md) | [三种布局](screenshots/ButtonGroup/Layouts.png) |
| [SplitButton](components/SplitButton.md)：分离主动作和更多选项 | [SplitButtonLayout](components/SplitButtonLayout.md)、[SplitButtonDefaults](components/SplitButtonDefaults.md) | [四种配色](screenshots/SplitButton/Variants.png) · [五档尺寸](screenshots/SplitButton/Sizes.png) |
| [FloatingActionButton](components/FloatingActionButton.md)：页面主操作 | [MediumFloatingActionButton](components/MediumFloatingActionButton.md)、[LargeFloatingActionButton](components/LargeFloatingActionButton.md) | [尺寸与配色](screenshots/FloatingActionButton/Variants.png) |
| [ExtendedFloatingActionButton](components/ExtendedFloatingActionButton.md)：用文字解释主操作，可折叠为图标 | [SmallExtendedFloatingActionButton](components/SmallExtendedFloatingActionButton.md)、[MediumExtendedFloatingActionButton](components/MediumExtendedFloatingActionButton.md)、[LargeExtendedFloatingActionButton](components/LargeExtendedFloatingActionButton.md) | [展开与收起](screenshots/ExtendedFloatingActionButton/Variants.png) |
| [FloatingActionButtonMenu](components/FloatingActionButtonMenu.md)：错峰展开一组操作 | [ToggleFloatingActionButton](components/ToggleFloatingActionButton.md)、[FloatingActionButtonMenuItem](components/FloatingActionButtonMenuItem.md) | [入口与菜单](screenshots/FloatingActionButtonMenu/Variants.png) |

## 内容与面板

| 用法 | 相关类型 | 效果截图 |
| --- | --- | --- |
| [Card](components/Card.md)：组织相关内容，支持整卡点击和裁剪时的内侧焦点环 | [ElevatedCard](components/ElevatedCard.md)、[OutlinedCard](components/OutlinedCard.md) | [三种卡片](screenshots/Card/Variants.png) |
| [Carousel](components/Carousel.md)：横向拖动浏览，支持单项或多项吸附、自由滑行和键盘逐项定位 | [HorizontalMultiBrowseCarousel](components/HorizontalMultiBrowseCarousel.md)、[HorizontalUncontainedCarousel](components/HorizontalUncontainedCarousel.md)、[HorizontalCenteredHeroCarousel](components/HorizontalCenteredHeroCarousel.md) | [三种轮播](screenshots/Carousel/Variants.png) |
| [Divider](components/Divider.md)：沿水平或垂直方向分隔内容 | [HorizontalDivider](components/HorizontalDivider.md)、[VerticalDivider](components/VerticalDivider.md) | [两种方向](screenshots/Divider/Orientations.png) |
| [List](components/List.md)：标准、分段列表与[父子项展开](components/List.md#展开与收起) | [ListItem](components/ListItem.md)、[SegmentedListItem](components/SegmentedListItem.md) | [标准与分段](screenshots/List/Variants.png) |
| [BottomSheet](components/BottomSheet.md)：在底部呈现补充内容，支持拖动和滚动 | [ModalBottomSheet](components/ModalBottomSheet.md)、[SheetState](components/SheetState.md)、[SheetValue](components/SheetValue.md) | [标准](screenshots/BottomSheet/Standard.png) · [模态](screenshots/BottomSheet/Modal.png) |
| [SideSheet](components/SideSheet.md)：在末端展示补充内容，支持 RTL | [ModalSideSheet](components/ModalSideSheet.md)、[SheetState](components/SheetState.md) | [标准](screenshots/SideSheet/Standard.png) · [模态](screenshots/SideSheet/Modal.png) |

## 选择与输入

| 用法 | 相关类型 | 效果截图 |
| --- | --- | --- |
| [Checkbox](components/Checkbox.md)：二态选择、父级汇总与半选 | [TriStateCheckbox](components/TriStateCheckbox.md)、[ToggleableState](components/ToggleableState.md) | [三种状态](screenshots/Checkbox/States.png) |
| [RadioButton](components/RadioButton.md)：由宿主维护互斥项 | [RadioButtonDefaults](components/RadioButtonDefaults.md)、[RadioButtonColors](components/RadioButtonColors.md) | [单选组](screenshots/RadioButton/States.png) |
| [Switch](components/Switch.md)：立即生效的二态设置，可自定义手柄内容 | [SwitchDefaults](components/SwitchDefaults.md)、[SwitchColors](components/SwitchColors.md) | [选中与禁用](screenshots/Switch/States.png) |
| [Chip](components/Chip.md)：筛选条件和已输入的实体 | [FilterChip](components/FilterChip.md)、[ElevatedFilterChip](components/ElevatedFilterChip.md)、[InputChip](components/InputChip.md) | [筛选与输入](screenshots/Chip/Variants.png) |
| [Slider](components/Slider.md)：连续或分级的单值、区间选择 | [RangeSlider](components/RangeSlider.md)、[VerticalSlider](components/VerticalSlider.md)、[SliderState](components/SliderState.md)、[RangeSliderState](components/RangeSliderState.md) | [单值、区间与垂直](screenshots/Slider/Variants.png) |
| [ScrollField](components/ScrollField.md)：在循环列表中滚动并吸附选项 | [ScrollFieldState](components/ScrollFieldState.md)、[ScrollFieldDefaults](components/ScrollFieldDefaults.md) | [数字滚轮](screenshots/ScrollField/Default.png) |
| [DatePicker](components/DatePicker.md)：单日和范围选择，支持停靠、模态、输入校验与键盘导航 | [DateRangePicker](components/DateRangePicker.md)、[DatePickerDialog](components/DatePickerDialog.md)、[DatePickerState](components/DatePickerState.md)、[DateRangePickerState](components/DateRangePickerState.md) | [日历](screenshots/DatePicker/Variants.png) · [输入](screenshots/DatePicker/Input.png) · [对话框](screenshots/DatePicker/DatePickerDialog.png) |
| [TimePicker](components/TimePicker.md)：表盘、键盘和循环滚轮共享时间状态 | [TimeInput](components/TimeInput.md)、[TimeScroll](components/TimeScroll.md)、[TimePickerDialog](components/TimePickerDialog.md)、[VibrantTimePickerDialog](components/VibrantTimePickerDialog.md) | [三种模式](screenshots/TimePicker/Variants.png) · [标准对话框](screenshots/TimePicker/TimePickerDialog.png) · [鲜明对话框](screenshots/TimePicker/VibrantTimePickerDialog.png) |
| [TextField](components/TextField.md)：填充与描边文本输入，浮动或外置标签 | [OutlinedTextField](components/OutlinedTextField.md)、[TextFieldLabelPosition](components/TextFieldLabelPosition.md)、[TextFieldLineLimits](components/TextFieldLineLimits.md) | [填充](screenshots/TextField/Filled.png) · [描边](screenshots/TextField/Outlined.png) · [配置](screenshots/TextField/Options.png) |

## 导航与应用栏

| 用法 | 相关类型 | 效果截图 |
| --- | --- | --- |
| [ShortNavigationBar](components/ShortNavigationBar.md)：窗口底部切换主目的地 | [ShortNavigationBarItem](components/ShortNavigationBarItem.md)、[ShortNavigationBarArrangement](components/ShortNavigationBarArrangement.md)、[NavigationItemIconPosition](components/NavigationItemIconPosition.md) | [排列方式](screenshots/ShortNavigationBar/Arrangements.png) |
| [WideNavigationRail](components/WideNavigationRail.md)：窗口起始侧的收起、展开或模态导航 | [ModalWideNavigationRail](components/ModalWideNavigationRail.md)、[WideNavigationRailItem](components/WideNavigationRailItem.md)、[WideNavigationRailState](components/WideNavigationRailState.md) | [内联](screenshots/WideNavigationRail/Inline.png) · [模态](screenshots/WideNavigationRail/Modal.png) |
| [Tab](components/Tab.md)：固定等宽主、次选项卡 | [LeadingIconTab](components/LeadingIconTab.md)、[PrimaryTabRow](components/PrimaryTabRow.md)、[SecondaryTabRow](components/SecondaryTabRow.md) | [固定](screenshots/Tabs/Fixed.png) |
| [PrimaryScrollableTabRow](components/PrimaryScrollableTabRow.md)：按内容宽度排列并跟随选择滚动 | [SecondaryScrollableTabRow](components/SecondaryScrollableTabRow.md)、[TabRowDefaults](components/TabRowDefaults.md) | [滚动](screenshots/Tabs/Scrollable.png) |
| [TopAppBar](components/TopAppBar.md)：紧凑标题栏，可带导航、操作与副标题 | [CenterAlignedTopAppBar](components/CenterAlignedTopAppBar.md)、[TopAppBarDefaults](components/TopAppBarDefaults.md)、[TopAppBarState](components/TopAppBarState.md) | [起始与居中](screenshots/TopAppBar/Compact.png) |
| [MediumFlexibleTopAppBar](components/MediumFlexibleTopAppBar.md)：支持滚动折叠的弹性标题区 | [LargeFlexibleTopAppBar](components/LargeFlexibleTopAppBar.md) | [中型与大型](screenshots/TopAppBar/Flexible.png) |
| [SearchTopAppBar](components/SearchTopAppBar.md)：嵌入可对齐、可自适应宽度的搜索框 | [SearchBarWidth](components/SearchBarWidth.md)、[SearchBarScrollState](components/SearchBarScrollState.md) | [搜索应用栏](screenshots/SearchBar/AppBar.png) |
| [SearchBar](components/SearchBar.md)：搜索入口与输入模板 | [SearchBarDefaults](components/SearchBarDefaults.md)、[SearchBarState](components/SearchBarState.md) | [入口](screenshots/SearchBar/Entry.png) |
| [ExpandedDockedSearchBar](components/ExpandedDockedSearchBar.md)：停靠搜索结果面板 | [ExpandedDockedSearchBarWithGap](components/ExpandedDockedSearchBarWithGap.md) | [停靠](screenshots/SearchBar/Docked.png) · [带间隙](screenshots/SearchBar/DockedWithGap.png) |
| [ExpandedFullScreenSearchBar](components/ExpandedFullScreenSearchBar.md)：紧凑窗口内的全屏搜索 | [ExpandedFullScreenContainedSearchBar](components/ExpandedFullScreenContainedSearchBar.md) | [全屏](screenshots/SearchBar/FullScreen.png) · [包含式](screenshots/SearchBar/Contained.png) |
| [FlexibleBottomAppBar](components/FlexibleBottomAppBar.md)：底部停靠工具栏，支持滚动隐藏 | [BottomAppBarDefaults](components/BottomAppBarDefaults.md)、[BottomAppBarState](components/BottomAppBarState.md)、[BottomAppBarScrollBehavior](components/BottomAppBarScrollBehavior.md) | [停靠](screenshots/Toolbars/Docked.png) |
| [HorizontalFloatingToolbar](components/HorizontalFloatingToolbar.md)：水平或垂直悬浮操作，可组合 FAB | [VerticalFloatingToolbar](components/VerticalFloatingToolbar.md)、[FloatingToolbarDefaults](components/FloatingToolbarDefaults.md)、[FloatingToolbarScrollBehavior](components/FloatingToolbarScrollBehavior.md) | [横向](screenshots/Toolbars/Horizontal.png) · [纵向](screenshots/Toolbars/Vertical.png) |

## 菜单、对话框与反馈

| 用法 | 相关类型 | 效果截图 |
| --- | --- | --- |
| [Menu](components/Menu.md)：传统与 Expressive 菜单，支持分组、单选、多选、滚动、键盘导航和级联子菜单 | [DropdownMenu](components/DropdownMenu.md)、[DropdownMenuPopup](components/DropdownMenuPopup.md)、[DropdownMenuGroup](components/DropdownMenuGroup.md)、[DropdownMenuItem](components/DropdownMenuItem.md)、[CheckableDropdownMenuItem](components/CheckableDropdownMenuItem.md)、[SelectableDropdownMenuItem](components/SelectableDropdownMenuItem.md) | [普通](screenshots/Menu/DropdownMenu.png) · [分组](screenshots/Menu/DropdownMenuPopup.png) |
| [Dialog](components/Dialog.md)：确认对话框和自定义模态内容，支持宿主绑定与关闭策略 | [AlertDialog](components/AlertDialog.md)、[BasicAlertDialog](components/BasicAlertDialog.md) | [确认](screenshots/Dialog/AlertDialog.png) · [自定义](screenshots/Dialog/BasicAlertDialog.png) |
| [Tooltip](components/Tooltip.md)：悬停、聚焦或程序触发的补充说明 | [TooltipBox](components/TooltipBox.md)、[PlainTooltip](components/PlainTooltip.md)、[RichTooltip](components/RichTooltip.md)、[TooltipState](components/TooltipState.md) | [简短与丰富提示](screenshots/Tooltip/Variants.png) |
| [Badge](components/Badge.md)：用圆点、数字或短文字表示状态 | [BadgedBox](components/BadgedBox.md)、[BadgeDefaults](components/BadgeDefaults.md) | [徽标与锚点](screenshots/Badge/Variants.png) |
| [Snackbar](components/Snackbar.md)：排队显示可关闭、可执行操作的短消息 | [SnackbarHost](components/SnackbarHost.md)、[SnackbarHostState](components/SnackbarHostState.md)、[SnackbarData](components/SnackbarData.md)、[SnackbarVisuals](components/SnackbarVisuals.md) | [消息与操作](screenshots/Snackbar/Variants.png) |
| [LoadingIndicator](components/LoadingIndicator.md)：以形状变化表示短时加载 | [ContainedLoadingIndicator](components/ContainedLoadingIndicator.md)、[LoadingIndicatorDefaults](components/LoadingIndicatorDefaults.md) | [独立与带容器](screenshots/LoadingIndicator/Variants.png) |
| [ProgressIndicator](components/ProgressIndicator.md)：确定进度或不确定时长的持续任务 | [LinearProgressIndicator](components/LinearProgressIndicator.md)、[CircularProgressIndicator](components/CircularProgressIndicator.md)、[LinearWavyProgressIndicator](components/LinearWavyProgressIndicator.md)、[CircularWavyProgressIndicator](components/CircularWavyProgressIndicator.md) | [直线、圆形与波浪](screenshots/ProgressIndicator/Variants.png) |
| [StateLayer](components/StateLayer.md)：原生 Qt Quick 状态反馈层，悬停、聚焦、按下、拖动互斥 | — | [四种状态](screenshots/StateLayer/Variants.png) |
| [RippleEffect](components/RippleEffect.md)：按下扩散、保持、释放淡出的涟漪 | — | [有界与无界](screenshots/RippleEffect/Variants.png) |

## 默认值、状态与样式类型

- **文字与图标按钮**：[ButtonColors](components/ButtonColors.md)、[ButtonDefaults](components/ButtonDefaults.md)、[ButtonElevation](components/ButtonElevation.md)、[ButtonShapes](components/ButtonShapes.md)、[ToggleButtonColors](components/ToggleButtonColors.md)、[ToggleButtonDefaults](components/ToggleButtonDefaults.md)、[ToggleButtonElevation](components/ToggleButtonElevation.md)、[ToggleButtonShapes](components/ToggleButtonShapes.md)、[ToggleButtonSize](components/ToggleButtonSize.md)、[ElevatedToggleButtonDefaults](components/ElevatedToggleButtonDefaults.md)、[FilledTonalToggleButtonDefaults](components/FilledTonalToggleButtonDefaults.md)、[OutlinedToggleButtonDefaults](components/OutlinedToggleButtonDefaults.md)、[IconButtonColors](components/IconButtonColors.md)、[IconButtonDefaults](components/IconButtonDefaults.md)、[IconButtonShapes](components/IconButtonShapes.md)、[IconToggleButtonColors](components/IconToggleButtonColors.md)、[IconToggleButtonShapes](components/IconToggleButtonShapes.md)、[SplitButtonShapes](components/SplitButtonShapes.md)。
- **悬浮按钮**：[FloatingActionButtonDefaults](components/FloatingActionButtonDefaults.md)、[FloatingActionButtonElevation](components/FloatingActionButtonElevation.md)、[ToggleFloatingActionButtonDefaults](components/ToggleFloatingActionButtonDefaults.md)。
- **卡片、列表与面板**：[CardColors](components/CardColors.md)、[CardDefaults](components/CardDefaults.md)、[CardElevation](components/CardElevation.md)、[CarouselDefaults](components/CarouselDefaults.md)、[CarouselState](components/CarouselState.md)、[DividerDefaults](components/DividerDefaults.md)、[ListItemColors](components/ListItemColors.md)、[ListItemDefaults](components/ListItemDefaults.md)、[ListItemElevation](components/ListItemElevation.md)、[ListItemShapes](components/ListItemShapes.md)、[BottomSheetDefaults](components/BottomSheetDefaults.md)、[ModalBottomSheetDefaults](components/ModalBottomSheetDefaults.md)、[ModalBottomSheetProperties](components/ModalBottomSheetProperties.md)。
- **选择与输入**：[CheckboxColors](components/CheckboxColors.md)、[CheckboxDefaults](components/CheckboxDefaults.md)、[ChipShapes](components/ChipShapes.md)、[FilterChipDefaults](components/FilterChipDefaults.md)、[InputChipDefaults](components/InputChipDefaults.md)、[SelectableChipColors](components/SelectableChipColors.md)、[SelectableChipElevation](components/SelectableChipElevation.md)、[ScrollFieldColors](components/ScrollFieldColors.md)、[SliderColors](components/SliderColors.md)、[SliderDefaults](components/SliderDefaults.md)、[TextFieldColors](components/TextFieldColors.md)、[TextFieldDefaults](components/TextFieldDefaults.md)、[OutlinedTextFieldDefaults](components/OutlinedTextFieldDefaults.md)。
- **日期与时间**：[DatePickerColors](components/DatePickerColors.md)、[DatePickerDefaults](components/DatePickerDefaults.md)、[DatePickerFormatter](components/DatePickerFormatter.md)、[DateRangePickerDefaults](components/DateRangePickerDefaults.md)、[DisplayMode](components/DisplayMode.md)、[SelectableDates](components/SelectableDates.md)、[TimeInputColors](components/TimeInputColors.md)、[TimeInputDefaults](components/TimeInputDefaults.md)、[TimePickerColors](components/TimePickerColors.md)、[TimePickerDefaults](components/TimePickerDefaults.md)、[TimePickerDialogDefaults](components/TimePickerDialogDefaults.md)、[TimePickerDisplayMode](components/TimePickerDisplayMode.md)、[TimePickerLayoutType](components/TimePickerLayoutType.md)、[TimePickerSelectionMode](components/TimePickerSelectionMode.md)、[TimePickerShapes](components/TimePickerShapes.md)、[TimePickerState](components/TimePickerState.md)。
- **导航与应用栏**：[NavigationItemColors](components/NavigationItemColors.md)、[ShortNavigationBarDefaults](components/ShortNavigationBarDefaults.md)、[ShortNavigationBarItemDefaults](components/ShortNavigationBarItemDefaults.md)、[WideNavigationRailColors](components/WideNavigationRailColors.md)、[WideNavigationRailDefaults](components/WideNavigationRailDefaults.md)、[WideNavigationRailItemDefaults](components/WideNavigationRailItemDefaults.md)、[WideNavigationRailValue](components/WideNavigationRailValue.md)、[ModalWideNavigationRailProperties](components/ModalWideNavigationRailProperties.md)、[TopAppBarColors](components/TopAppBarColors.md)、[SearchBarColors](components/SearchBarColors.md)、[SearchTopAppBarColors](components/SearchTopAppBarColors.md)。
- **悬浮工具栏**：[FloatingToolbarColors](components/FloatingToolbarColors.md)、[FloatingToolbarExitDirection](components/FloatingToolbarExitDirection.md)、[FloatingToolbarHorizontalFabPosition](components/FloatingToolbarHorizontalFabPosition.md)、[FloatingToolbarState](components/FloatingToolbarState.md)、[FloatingToolbarVerticalFabPosition](components/FloatingToolbarVerticalFabPosition.md)。
- **菜单与反馈**：[AlertDialogDefaults](components/AlertDialogDefaults.md)、[MenuAnchorPosition](components/MenuAnchorPosition.md)、[DropdownMenuPopupPositionProvider](components/DropdownMenuPopupPositionProvider.md)、[MenuDefaults](components/MenuDefaults.md)、[MenuGroupShapes](components/MenuGroupShapes.md)、[MenuItemColors](components/MenuItemColors.md)、[MenuItemShapes](components/MenuItemShapes.md)、[SelectableMenuItemColors](components/SelectableMenuItemColors.md)、[RichTooltipColors](components/RichTooltipColors.md)、[TooltipAnchorPosition](components/TooltipAnchorPosition.md)、[TooltipDefaults](components/TooltipDefaults.md)、[SnackbarDefaults](components/SnackbarDefaults.md)、[SnackbarDuration](components/SnackbarDuration.md)、[SnackbarResult](components/SnackbarResult.md)、[ProgressIndicatorDefaults](components/ProgressIndicatorDefaults.md)、[WavyProgressIndicatorDefaults](components/WavyProgressIndicatorDefaults.md)。

## 使用约定

- 接口以 [AndroidX Compose Material 3](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) 1.5.0 为基准，外观参照 [Material 3 Expressive](https://m3.material.io/components)。Qt 适配和已知限制见各组件页。尺寸为逻辑像素，主题角色与动效见 [Appearance.qml](../src/theme/Appearance.qml)。
- 点击回调写为 `onClick: () => save()`，不要在属性初始化时执行操作。受控组件由宿主绑定 `checked`、`selected` 或 `expanded` 并处理变更请求。内容参数使用默认子项或具名 `Component` 插槽。
- 标准和模态面板共用 `sheetState`，避免与 Qt Quick 的 `Item.state` 冲突。侧边面板是项目扩展。全屏对话框、停靠日期选择及纵向整页轮播在 Gallery 里组合展示，不是额外的组件类型。
- 交互状态层与涟漪是独立的公开基础组件；非零标高不必然产生可见阴影。截图记录静态效果或动效中的采样帧，键盘、指针和状态切换请在 Gallery 中体验。

## 截图生成与核对

[场景源码](../tools/screenshots/) 与 [PNG 目录](screenshots/) 的相对路径一一对应，例如 `tools/screenshots/Button/Sizes.qml` 对应 `docs/screenshots/Button/Sizes.png`。在仓库根目录运行，要求 `qmltestrunner` 在 PATH 中，且使用已启用 `MD3E_WITH_MCU` 的本地构建。以下以 `build-gallery` 为构建目录：

```bash
tools/gallery/sync-preview-qml.sh build-gallery/gallery-preview build-gallery/qml
# 全部场景
tools/screenshots/render.sh build-gallery/gallery-preview/qml
# 或只更新指定家族、场景
tools/screenshots/render.sh build-gallery/gallery-preview/qml Button Toolbars/Horizontal
```

[捕获器](../tools/screenshots/Capture.qml) 使用 MCU、种子色 `#669cb1`、颜色规范 2025、1 倍缩放和 Qt Quick 软件后端。场景显式设置宽高，可在 `prepare()` 中打开菜单、面板等，`settleMs` 控制取帧等待时间。字体、区域设置、Qt 版本与动画采样时刻会影响像素。请安装 Material Symbols Rounded 字体，并在更新后检查明暗两侧的内容、遮罩、边界和文字。
