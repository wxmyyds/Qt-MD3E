# 组件总览

本文件集中列出 Qt-MD3E 现有组件、主要功能与可用变体。各组件的外观状态、配色角色、尺寸与圆角、动效、公开接口及已知限制，请查看对应的独立文档。

组件默认颜色统一从 [`Theme.colors` 的 46 个语义角色](ARCHITECTURE.md#颜色角色) 读取；状态层与涟漪使用交互透明度，不单独占用颜色角色。

## 规范与验收依据

所有组件的设计与交互以 [Material Design 3 官方组件目录](https://m3.material.io/components) 为首要依据。有 Expressive 更新时采用更新后的规范。请从组件页面核对概览、使用指南、规格图及令牌和无障碍要求，不以第三方组件的外观代替官方行为说明。

例如，[Button](https://m3.material.io/components/buttons/specs) 和 [IconButton](https://m3.material.io/components/icon-buttons/specs) 各有独立规格；状态层与涟漪则结合 [状态层](https://m3.material.io/foundations/interaction/states/state-layers)、[状态应用](https://m3.material.io/foundations/interaction/states/applying-states) 和宿主组件规格核对。

每次新增或修改组件时，在独立文档中链接对应官方页面，说明实际支持的组合、鼠标和触控、键盘与辅助技术行为，并列出项目选择和已知差异。下表描述当前实现，不代表全部官方能力均已支持。

## 组件索引

| 组件 | 主要功能 | 可用变体 | 文档 |
| --- | --- | --- | --- |
| StateLayer | 交互表面状态层，提供 hover / focus / press / selected 的色调叠加与过渡动画 | 无变体；状态由 `hovered`、`focused`、`pressed`、`selected` 组合 | [StateLayer](components/StateLayer.md) |
| Button | MD3E 通用按钮，带状态层、按下形状形变与涟漪反馈，支持纯文本、图标+文字、仅图标内容模式 | 变体：`filled`、`tonal`、`outlined`、`text`；内容模式：`text`、`iconText`、`iconOnly`；尺寸：`small`、`medium`、`large`、`extraLarge` | [Button](components/Button.md) |
| RippleEffect | 可复用的涟漪反馈，从指定点扩散并随释放快速收尾 | 无变体；通过 `color`、`shapeRadius`、`fadeInDuration`、`expandDuration`、`fadeOutDuration` 等属性配置 | [RippleEffect](components/RippleEffect.md) |
| IconButton | 图标按钮，带状态层、按下涟漪与可选选中态，可仅图标或图标加文字 | 变体：`filled`、`tonal`、`outlined`、`standard`；外形：`circle`、`square`；尺寸：`small`、`medium`、`large`、`extraLarge` | [IconButton](components/IconButton.md) |

## 说明

- 组件按验收顺序逐个加入，未验收的组件不会出现在本表。
- “可用变体”列出组件公开的主要样式分支；无样式分支的组件标注其状态维度。
- 新增或修改组件时，必须同步更新本表及对应组件的独立文档。
