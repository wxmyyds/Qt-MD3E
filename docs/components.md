# 组件总览

[返回首页](../README.md) · [Gallery 预览](gallery.md) · [主题与颜色角色](ARCHITECTURE.md#颜色角色)

`MD3E.Components` 提供以下公开类型。示例统一使用 `import MD3E.Components as M`，例如 `M.Button`。点击组件名查看用法、公开接口、尺寸、状态、无障碍行为和已知限制。

## 按钮与按钮组

| 组件 | 用途 | 变体与配置 |
| --- | --- | --- |
| [Button](components/Button.md) | 带文字的普通或切换按钮，可带前置图标；普通 `filled` 悬停只显示状态层 | `elevated`、`filled`、`tonal`、`outlined`、`text`（仅普通）；圆形或方形，五档尺寸 |
| [IconButton](components/IconButton.md) | 仅显示图标的普通或切换按钮，`text` 提供无障碍名称与提示 | `filled`、`tonal`、`outlined`、`standard`；五档尺寸，`widthOption` 支持 `narrow`、`uniform`、`wide` |
| [ButtonGroup](components/ButtonGroup.md) | 单行组合文字按钮和图标按钮，支持方向键导航，悬停不额外抬升 | `standard` 支持独立、单选、多选及按压扩展比例 `expandedRatio`；`connected` 支持单选、多选，可要求保留选择 |
| [SplitButton](components/SplitButton.md) | 主段执行操作，尾段打开相关菜单，支持键盘和 RTL | 五档尺寸，四种配色，段间距 `spacing` 默认 2 dp；主段支持文字、图文或仅图标；菜单支持操作、单选、多选及级联 |

## 悬浮操作

| 组件 | 用途 | 变体与配置 |
| --- | --- | --- |
| [FloatingActionButton](components/FloatingActionButton.md) | 用图标突出页面主操作，内置简短提示 | `fab`、`medium`、`large`；`primary`、`secondary`、`tertiary` 及对应的三种容器配色 |
| [ExtendedFloatingActionButton](components/ExtendedFloatingActionButton.md) | 单行文字，可带图标；有图标时支持收展 | `small`、`medium`、`large`；沿用普通 FAB 的六种配色，收起后显示提示 |
| [FloatingActionButtonMenu](components/FloatingActionButtonMenu.md) | 从普通 FAB 错峰展开 2～6 个相关操作，操作项无阴影 | 三档入口尺寸、六种入口配色，短窗口中列表在固定关闭按钮后方滚动 |

## 内容容器

| 组件 | 用途 | 变体与配置 |
| --- | --- | --- |
| [Card](components/Card.md) | 将同一主题的内容和操作放入自由布局的卡片，可选整卡点击或卡内独立操作 | `filled`、`elevated`、`outlined`；支持拖动状态、键盘焦点和禁用配色 |
| [Carousel](components/Carousel.md) | 按需加载自由内容委托，支持拖动、连续滚动、键盘和 RTL | 多项浏览、无边界、多宽高比无边界、主项、居中主项、全屏；支持减少动效和独立控制用户滚动 |
| [Divider](components/Divider.md) | 用细线区分内容组或并排区域 | 水平、垂直；通栏、单端或双端缩进，支持 RTL 及线厚和颜色覆盖 |
| [List](components/List.md) | 按需加载列表项，管理键盘导航、选择和展开 | 标准、分段；单操作、多操作、单选、多选、只读 |
| [ListItem](components/ListItem.md) | 为列表展示文字、头像、图标和操作 | 前置、正文、尾部插槽；按内容采用 56、72、88 dp 最小行高，尾部操作覆盖主行高度 |

## 侧边面板

| 组件 | 用途 | 变体与配置 |
| --- | --- | --- |
| [SideSheet](components/SideSheet.md) | 在正文末端显示筛选、详情等补充信息，为面板预留空间 | 标准、贴边或悬离、可选返回与固定操作区 |
| [ModalSideSheet](components/ModalSideSheet.md) | 在窗口上方显示侧边操作，遮罩阻止背景交互 | 模态、贴边或悬离、RTL，与标准款共用 [SheetState](components/SheetState.md) |

## 底部面板

| 组件 | 用途 | 变体与配置 |
| --- | --- | --- |
| [BottomSheet](components/BottomSheet.md) | 在宿主底部展示补充内容，保留背景交互 | 标准面板、可选手柄、拖动和内容滚动 |
| [ModalBottomSheet](components/ModalBottomSheet.md) | 在当前窗口上方展示操作，阻止背景交互 | 模态面板、遮罩、返回与焦点管理 |
| [SheetState](components/SheetState.md) | 管理显示、隐藏和高度切换 | 允许状态集合、变更确认、半展开与展开 |
| [BottomSheetDefaults.DragHandle](components/BottomSheetDefaults.md) | 两款面板共用的手柄标记 | 可调整尺寸、圆角和颜色 |

## 选择控件

| 组件 | 用途 | 变体与配置 |
| --- | --- | --- |
| [CheckBox](components/CheckBox.md) | 在相关选项中多选，或用父项汇总、全选和清空 | 二态、半选、错误和禁用；可点击标签、独立方框、键盘和 RTL |
| [RadioButton](components/RadioButton.md) | 从一组互斥选项中选择一项，由宿主管理选中值 | 可直接交互或由整行接管；支持方向键循环选择、禁用和 RTL |
| [Switch](components/Switch.md) | 切换立即生效的独立设置 | 无图标、仅开启时有图标、两态图标；支持拖动、父行接管和 RTL |
| [SwitchDefaults](components/SwitchDefaults.md) | 提供开关默认值 | 图标尺寸与主题颜色工厂 |
| [SwitchColors](components/SwitchColors.md) | 配置开关各状态的颜色 | 手柄、轨道、描边和图标，支持复制与覆盖 |
| [ScrollField](components/ScrollField.md) | 循环滚动选择数值或单位，居中吸附 | 数字或自定义内容，支持触摸、滚轮和键盘；手输由宿主提供 |
| [ScrollFieldState](components/ScrollFieldState.md) | 观察滚轮当前值、目标值和滚动状态 | 初始索引、立即定位和动画定位 |
| [Chip](components/Chip.md) | 筛选内容或表示用户输入，主操作与尾部操作独立 | 筛选标签支持描边、抬升、菜单和移除；输入标签支持图标、头像和移除 |
| [DatePicker](components/DatePicker.md) | 选择或键入公历日期，支持键盘导航、滑动切月与日期上下限校验 | 停靠式日期选择器、模态日期选择器、模态日期输入框；两种模态支持单日与范围，可互相切换 |
| [TimePicker](components/TimePicker.md) | 拖动滚轮、点选表盘或键入时分，支持键盘操作和 12/24 小时制，时段固定显示 AM/PM | 滚轮时间选择器和输入式时间选择器可内联或模态；表盘仅模态，点按吸附至 5 分钟，拖动精确到分钟 |
| [Slider](components/Slider.md) | 沿水平轨道连续或按步进刻度选择单个数值 | 标准或居中轨道、XS–XL 五档尺寸、M/L/XL 内嵌图标、可选数值气泡、键盘与 RTL |
| [VerticalSlider](components/VerticalSlider.md) | 沿垂直轨道选择单个数值，默认顶部为最小值 | 复用滑块状态、五档尺寸、标准或居中轨道与内嵌图标 |
| [RangeSlider](components/RangeSlider.md) | 用起止双手柄沿水平轨道选择不交叉的数值范围 | 连续或离散步进、五档尺寸、单次仅显示当前手柄数值气泡、双手柄独立键盘焦点 |
| [SliderState](components/SliderState.md) | 管理单值滑块的数值、区间、步进和拖动状态 | 支持自动夹取、步进吸附和关闭自动吸附 |
| [RangeSliderState](components/RangeSliderState.md) | 管理区间滑块的起止数值与约束 | 保证 `startValue <= endValue`，支持连续和离散步进 |
| [SliderDefaults](components/SliderDefaults.md) | 提供滑块尺寸枚举、配色及默认手柄、轨道与气泡模板 | `Size`、`Colors`、`Thumb`、`Track`、`CenteredTrack`、`ValueIndicator` |

## 导航

| 组件 | 用途 | 变体与配置 |
| --- | --- | --- |
| [NavigationBar](components/NavigationBar.md) | 底部导航，垂直布局 3–5 项，水平布局最多 6 项，无阴影 | 垂直堆叠（平分宽度）或水平并排（固定等宽居中）；支持数据数组与子组件声明、徽标、字号缩放和 RTL |
| [NavigationBarItem](components/NavigationBarItem.md) | 声明导航栏中的单个目的地，承载图标、标签、胶囊指示器与可选徽标 | 选中时胶囊从图标中心水平展开，图标填充、标签加粗；状态层、涟漪和键盘焦点环收敛于胶囊区域 |
| [NavigationRail](components/NavigationRail.md) | 在窗口起始侧切换 3–7 个主目的地 | 收起、标准展开与模态展开，支持隐藏、菜单、内嵌 FAB、次级目的地及 RTL |
| [NavigationRailItem](components/NavigationRailItem.md) | 声明可整行激活的导航轨目的地 | 收起时上下排列，展开时图文并排，支持徽标、分组标题和预选 |
| [Tab](components/Tab.md) | 选项卡 | 文字、图标、上下图文或自定义内容；外控选中和点击 |
| [LeadingIconTab](components/LeadingIconTab.md) | 前置图标选项卡 | 行内排列图标和文字，支持 RTL |
| [PrimaryTabRow](components/PrimaryTabRow.md) | 固定主选项卡栏 | 等宽排列，短指示器跟随内容 |
| [SecondaryTabRow](components/SecondaryTabRow.md) | 固定次选项卡栏 | 等宽排列，指示器覆盖整项 |
| [PrimaryScrollableTabRow](components/PrimaryScrollableTabRow.md) | 可滚动主选项卡栏 | 按内容分配宽度，选中项尽量居中 |
| [SecondaryScrollableTabRow](components/SecondaryScrollableTabRow.md) | 可滚动次选项卡栏 | 长标题横向滚动，整项宽指示器 |
| [TabRowDefaults](components/TabRowDefaults.md) | 选项卡栏默认值 | 主题颜色、滚动尺寸和两种指示器 |

## 应用栏

| 组件 | 用途 | 变体与配置 |
| --- | --- | --- |
| [TopAppBar](components/TopAppBar.md) | 小型页面标题栏 | 起始或居中标题、可选副标题、导航和操作 |
| [MediumFlexibleTopAppBar](components/MediumFlexibleTopAppBar.md) | 中型灵活标题栏 | 112 / 136 dp，可换行并折叠到小型栏 |
| [LargeFlexibleTopAppBar](components/LargeFlexibleTopAppBar.md) | 大型灵活标题栏 | 120 / 152 dp，可换行并折叠到小型栏 |
| [AppBarWithSearch](components/AppBarWithSearch.md) | 带搜索框的应用栏 | 复用停靠或全屏搜索，支持框外操作 |
| [TopAppBarDefaults](components/TopAppBarDefaults.md) | 对接 Flickable | 固定、反向即显、回顶展开 |
| [TopAppBarState](components/TopAppBarState.md) | 标题栏滚动状态 | 偏移、收起和重叠比例 |
| [SearchBarScrollState](components/SearchBarScrollState.md) | 搜索栏滚动状态 | 配合 [SearchBarDefaults](components/SearchBarDefaults.md) 反向即显 |

## 工具栏

操作容器采用 Compose Material 3 1.5.0 的名称，覆盖停靠、横向悬浮、纵向悬浮，以及标准 / 鲜明配色。悬浮栏可保留主操作或收起到 FAB；不新增旧版 BottomAppBar。

| 组件 | 用途 | 变体与配置 |
| --- | --- | --- |
| [FlexibleBottomAppBar](components/FlexibleBottomAppBar.md) | 底部通栏工具栏 | 64 dp、直角、均分或固定间距、可选滚动隐藏 |
| [HorizontalFloatingToolbar](components/HorizontalFloatingToolbar.md) | 横向上下文操作 | 64 dp、全圆角、两端可收起或配套 FAB |
| [VerticalFloatingToolbar](components/VerticalFloatingToolbar.md) | 宽屏纵向操作 | 宽 64 dp、建议留边 24 dp、可选上下 FAB |
| [BottomAppBarDefaults](components/BottomAppBarDefaults.md) | 停靠栏默认值 | 内容内距、排列、ExitAlwaysScrollBehavior |
| [BottomAppBarState](components/BottomAppBarState.md) | 停靠栏滚动状态 | 偏移、边界和收起比例 |
| [BottomAppBarScrollBehavior](components/BottomAppBarScrollBehavior.md) | 停靠栏滚动行为 | Flickable、拖动、半程吸附 |
| [FloatingToolbarDefaults](components/FloatingToolbarDefaults.md) | 悬浮栏默认值及配套项 | 配色工厂、Standard/VibrantFloatingActionButton、滚动阈值助手 |
| [FloatingToolbarColors](components/FloatingToolbarColors.md) | 悬浮栏颜色 | 标准 / 鲜明栏体与 FAB 四个颜色字段 |
| [FloatingToolbarState](components/FloatingToolbarState.md) | 悬浮栏位置状态 | 出屏偏移和布局行程 |
| [FloatingToolbarScrollBehavior](components/FloatingToolbarScrollBehavior.md) | 悬浮栏整栏出屏 | 纵向滚动驱动四个方向移出 |
| [FloatingToolbarExitDirection](components/FloatingToolbarExitDirection.md) | 出屏方向 | Bottom、Top、Start、End |
| [FloatingToolbarHorizontalFabPosition](components/FloatingToolbarHorizontalFabPosition.md) | 横向 FAB 位置 | Start / End，跟随 RTL |
| [FloatingToolbarVerticalFabPosition](components/FloatingToolbarVerticalFabPosition.md) | 纵向 FAB 位置 | Top / Bottom |

## 文本框

| 组件 | 用途 | 变体与配置 |
| --- | --- | --- |
| [TextField](components/TextField.md) | 填充式文本框 | 框内浮动标签、单行提交、多行编辑与错误提示 |
| [OutlinedTextField](components/OutlinedTextField.md) | 描边式文本框 | 透明容器、细描边与框内浮动标签 |
| [TextFieldDefaults](components/TextFieldDefaults.md) | 填充式文本框默认值 | 尺寸、内距和主题配色工厂 |
| [OutlinedTextFieldDefaults](components/OutlinedTextFieldDefaults.md) | 描边式文本框默认值 | 尺寸、内距和主题配色工厂 |
| [TextFieldColors](components/TextFieldColors.md) | 文本框配色 | 两种变体的四态颜色和选区配色 |
| [TextFieldLabelPosition](components/TextFieldLabelPosition.md) | 文本框标签位置 | 框内浮动、始终缩小或固定在上方 |
| [TextFieldLineLimits](components/TextFieldLineLimits.md) | 文本框行数限制 | 单行提交、多行换行和可见行数范围 |

## 搜索

| 组件 | 用途 | 变体与配置 |
| --- | --- | --- |
| [SearchBar](components/SearchBar.md) | 当前视图的包含式搜索入口 | 与停靠或全屏展开布局共享输入模板 |
| [SearchBarDefaults.InputField](components/SearchBarDefaults.md) | 单行查询输入和提交 | 提示、前后图标、前后缀、只读和禁用 |
| [SearchBarState](components/SearchBarState.md) | 管理展开和收起 | 观察进度、动画切换和立即定位 |
| [ExpandedDockedSearchBarWithGap](components/ExpandedDockedSearchBarWithGap.md) | 在搜索条下方显示建议和结果 | 带间隙的圆角面板和遮罩 |
| [ExpandedFullScreenContainedSearchBar](components/ExpandedFullScreenContainedSearchBar.md) | 在紧凑窗口内全屏搜索 | 胶囊输入框、结果插槽和安全边距 |

## 菜单与提示

| 组件 | 用途 | 变体与配置 |
| --- | --- | --- |
| [Snackbar](components/Snackbar.md) | 显示不中断操作的简短反馈 | 单行、双行、可选文字操作、关闭按钮、操作另起一行 |
| [SnackbarHost](components/SnackbarHost.md) | 依次呈现消息并管理计时、播报和键盘焦点 | 默认消息条或自定义委托，底部居中、支持 RTL |
| [SnackbarHostState](components/SnackbarHostState.md) | 持有当前消息，按加入顺序返回各次操作结果 | showSnackbar 支持参数和 SnackbarVisuals，返回 Promise |
| [SnackbarDefaults](components/SnackbarDefaults.md) | 提供主题驱动的形状和颜色 | 只读单例，支持组件级覆盖 |
| [SnackbarData](components/SnackbarData.md) | 关联消息内容与完成操作 | performAction()、dismiss()，仅首次生效 |
| [SnackbarVisuals](components/SnackbarVisuals.md) | 定义正文、操作、关闭选项和时长 | 可复用的声明式消息参数 |
| [SnackbarDuration](components/SnackbarDuration.md) | 选择短时、长时或常驻消息 | Short、Long、Indefinite |
| [SnackbarResult](components/SnackbarResult.md) | 区分用户执行操作与关闭提示 | Dismissed、ActionPerformed |
| [Dialog](components/Dialog.md) | 阻断背景交互，提示重要信息、确认操作或编辑表单 | 显式选择基本对话框或全屏对话框，后者覆盖当前窗口，保存操作始终可用并在提交时校验 |
| [Menu](components/Menu.md) | 从按下点、控件或指定坐标展开，支持分组、级联和键盘导航 | `standard`、`vibrant` 两种配色；操作、单选、多选；可滚动时指示条常驻 |
| [Tooltip](components/Tooltip.md) | 提供操作标签或补充说明 | `plain` 显示简短文字；`rich` 支持标题、正文、最多两个文字操作和常驻显示 |
| [Badge](components/Badge.md) | 在宿主图标末端提示未读、数量或状态 | 小圆点、大徽标（数字、`999+` 或短文本），支持从右向左布局（RTL） |
| [LoadingIndicator](components/LoadingIndicator.md) | 用 7 种 M3 形状循环形变旋转提示短时加载，也支持 0..1 进度驱动 | 默认无容器、带圆形容器；支持 24–240 dp 等比缩放与延迟显示防闪烁 |
| [ProgressIndicator](components/ProgressIndicator.md) | 实时显示较长任务进度，支持从不确定平滑过渡为确定进度 | `linear`、`circular`；平直或波浪形状，可配置 `color`、`strokeWidth`、波长、轨道与停止点 |

## 交互反馈

| 组件 | 用途 | 变体与配置 |
| --- | --- | --- |
| [StateLayer](components/StateLayer.md) | 绘制一个生效的交互状态层，禁用时立即隐藏 | `hovered`、`focused`、`pressed`、`dragged`；`activeState` 表示当前状态 |
| [RippleEffect](components/RippleEffect.md) | 按下时扩散，长按保持，释放后淡出 | `bounded` 默认有界，无界时从中心扩散；可指定目标 `radius`，读取 `currentRadius` |

## 共用规则

- 默认颜色来自 `Theme.colors`，样式令牌集中在 [Appearance.qml](../src/theme/Appearance.qml)。按钮和菜单项在涟漪期间隐藏状态层，避免重复叠加。
- 键盘焦点环与鼠标悬停反馈分开显示。Button 和 IconButton 在自身或祖先隐藏时取消按压并释放焦点；配置无效时不接受输入。
- 设计依据为 [Material Design 3 官方组件目录](https://m3.material.io/components)，优先采用 Expressive 规范。基础反馈结合 [状态层](https://m3.material.io/foundations/interaction/states/state-layers)、[状态应用](https://m3.material.io/foundations/interaction/states/applying-states) 和宿主规格核对。官方资料存在差异或未明确规定的行为，在各组件文档中单独说明。
