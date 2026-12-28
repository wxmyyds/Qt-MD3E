# CardElevation 卡片标高

[Card](Card.md) · [CardDefaults](CardDefaults.md) · [截图](../screenshots/Card/Variants.png)

`CardElevation` 记录 `defaultElevation`、`pressedElevation`、`focusedElevation`、`hoveredElevation`、`draggedElevation` 和 `disabledElevation`，单位为 Qt 逻辑像素。卡片通过 `resolve(interactive, enabled, hovered, focused, pressed, dragged)` 选择当前值。

![卡片变体](../screenshots/Card/Variants.png)

Compose 对非交互卡不应用交互状态；Qt 版本在 `onClick` 或 `interactionSource` 存在时才解析状态。默认工厂值：填充卡 `0/0/0/1/6/0`，抬升卡 `1/1/1/3/8/1`，描边卡 `0/0/0/0/6/0`。
