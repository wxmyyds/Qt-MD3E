# 组件总览

本文件集中列出 Qt-MD3E 现有组件、主要功能与可用变体。各组件的外观状态、配色角色、尺寸与圆角、动效、公开接口及已知限制，请查看对应的独立文档。

组件默认颜色统一从 [`Theme.colors` 的 46 个语义角色](ARCHITECTURE.md#颜色角色) 读取；状态层与涟漪使用交互透明度，不单独占用颜色角色。

## 规范与验收依据

组件设计与交互以 [Material Design 3 官方组件目录](https://m3.material.io/components) 为依据，优先采用 Expressive 规范。验收时请核对官方概览、使用指南、规格图、设计令牌和无障碍要求。

例如，[Button](https://m3.material.io/components/buttons/specs) 和 [IconButton](https://m3.material.io/components/icon-buttons/specs) 各有独立规格；状态层与涟漪则结合 [状态层](https://m3.material.io/foundations/interaction/states/state-layers)、[状态应用](https://m3.material.io/foundations/interaction/states/applying-states) 和宿主组件规格核对。

每次新增或修改组件时，在独立文档中链接对应官方页面，说明实际支持的组合、鼠标和触控、键盘与辅助技术行为，并列出项目选择和已知差异。下表描述当前实现，不代表全部官方能力均已支持。

## 组件索引

| 组件 | 主要功能 | 可用变体 | 文档 |
| --- | --- | --- | --- |
| StateLayer | 用内容色绘制单层交互反馈，禁用时立即隐藏 | `hovered`、`focused`、`pressed`、`dragged`；`activeState` 表示当前生效状态 | [StateLayer](components/StateLayer.md) |
| Button | 普通或切换按钮，必含文字，支持前置图标和状态标高；仅图标操作使用 IconButton | 配色：`elevated`、`filled`、`tonal`、`outlined`、`text`（仅普通）；形状：`round`、`square`；尺寸：`extraSmall` 至 `extraLarge` 五档 | [Button](components/Button.md) |
| RippleEffect | 从按下点扩散到当前表面中心，长按保持、释放后淡出，随尺寸更新 | 有界涟漪；可配置颜色、圆角、强度、初始半径系数和时长，`targetDiameter` 只读 | [RippleEffect](components/RippleEffect.md) |
| IconButton | 仅图标的普通或切换按钮，可指定选中图标，`text` 提供无障碍名称和悬停、聚焦、长按提示 | 配色：`filled`、`tonal`、`outlined`、`standard`；形状：`round`、`square`；五档尺寸；宽度：`narrow`、`default`、`wide` | [IconButton](components/IconButton.md) |
| ButtonGroup | 单行组合 Button 和 IconButton，支持按压联动、等宽连接、键盘导航与 RTL | `standard`（独立、单选或多选）、`connected`（单选或多选）；可要求保留选择 | [ButtonGroup](components/ButtonGroup.md) |
| FloatingActionButton | 执行屏幕主操作的悬浮图标按钮，内置 Plain Tooltip | 尺寸：`fab`、`medium`、`large`；配色：`primary`、`secondary`、`tertiary` 及三种对应的 `*Container` 样式 | [FloatingActionButton](components/FloatingActionButton.md) |
| ExtendedFloatingActionButton | 带单行文字的悬浮主操作按钮，图标可选；有图标时支持收展 | 尺寸：`small`、`medium`、`large`；沿用 FAB 六种配色，收起后显示 Plain Tooltip | [ExtendedFloatingActionButton](components/ExtendedFloatingActionButton.md) |
| FloatingActionButtonMenu | 普通 FAB 错峰展开 2～6 个相关操作，支持键盘导航、短窗口在关闭按钮后滚动和 RTL | 三档入口尺寸、六种入口配色，对应三套菜单配色 | [FloatingActionButtonMenu](components/FloatingActionButtonMenu.md) |
| Menu | 从按下点、控件或指定坐标缩放展开，支持分组、级联和键盘导航，可滚动时常驻指示条 | `standard`、`vibrant` 两种配色；标准和分组布局；操作、单选、多选 | [Menu](components/Menu.md) |
| Tooltip | 提供 Plain 操作标签与带二级阴影的 Rich 补充说明，支持悬停、聚焦、长按与点击后常驻，最多两个文字操作 | `plain`、`rich` | [Tooltip](components/Tooltip.md) |
| Badge | 在图标末端显示未读提示、数量或简短状态，支持 RTL 定位和显隐动效 | 小圆点、大徽标（数字计数、`999+`、短文本） | [Badge](components/Badge.md) |

## 说明

- Button、FAB 系列和 Rich Tooltip 共用内部阴影绘制。IconButton 的提示间距按可见边缘计算。菜单项和按钮都在涟漪期间隐藏状态层。
- Button 和 IconButton 在自身或祖先隐藏时取消按压并释放焦点；配置无效时不接受输入。
- 组件按验收顺序逐个加入，未验收的组件不会出现在本表。
- “可用变体”列出组件公开的主要样式分支；无样式分支的组件标注其状态维度。
- 新增或修改组件时，必须同步更新本表及对应组件的独立文档。
