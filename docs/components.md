# 组件总览

本文件集中列出 Qt-MD3E 现有组件、主要功能与可用变体。各组件的外观状态、配色角色、尺寸与圆角、动效、公开接口及已知限制，请查看对应的独立文档。

## 组件索引

| 组件 | 主要功能 | 可用变体 | 文档 |
| --- | --- | --- | --- |
| StateLayer | 交互表面状态层，提供 hover / focus / press / selected 的色调叠加与过渡动画 | 无变体；状态由 `hovered`、`focused`、`pressed`、`selected` 组合 | [StateLayer](components/StateLayer.md) |
| Button | MD3E 通用按钮，带状态层、按下形状形变与涟漪反馈 | 变体：`filled`、`tonal`、`text`；尺寸：`small`、`medium`、`large`、`extraLarge` | [Button](components/Button.md) |
| RippleEffect | 可复用的涟漪反馈，从指定点扩散并随释放快速收尾 | 无变体；通过 `color`、`shapeRadius`、`duration` 等属性配置 | [RippleEffect](components/RippleEffect.md) |
| IconButton | 图标按钮，带状态层、按下涟漪与可选选中态，可仅图标或图标加文字 | 变体：`filled`、`tonal`、`outlined`、`standard`；外形：`circle`、`square`；尺寸：`small`、`medium`、`large`、`extraLarge` | [IconButton](components/IconButton.md) |
| IconButton | 图标按钮，带状态层、按下涟漪与可选选中态，可仅图标或图标加文字 | 变体：`filled`、`tonal`、`outlined`、`standard`；外形：`circle`、`square`；尺寸：`small`、`medium`、`large`、`extraLarge` | [IconButton](components/IconButton.md) |

## 说明

- 组件按验收顺序逐个加入，未验收的组件不会出现在本表。
- “可用变体”列出组件公开的主要样式分支；无样式分支的组件标注其状态维度。
- 新增或修改组件时，必须同步更新本表及对应组件的独立文档。
