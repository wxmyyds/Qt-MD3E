# SelectableChipElevation

[Chip](Chip.md) · [FilterChipDefaults](FilterChipDefaults.md) · [InputChipDefaults](InputChipDefaults.md) · [截图](../screenshots/Chip/Variants.png)

`SelectableChipElevation` 保存 `elevation`、`pressedElevation`、`focusedElevation`、`hoveredElevation`、`draggedElevation` 和 `disabledElevation`，并提供 `resolve(enabled, hovered, focused, pressed, dragged)`。

![Chip 标高](../screenshots/Chip/Variants.png)

普通 FilterChip 默认静止 0、悬停按令牌轻微抬升；ElevatedFilterChip 默认静止 Level1、悬停 Level2。InputChip 使用自己的工厂。拖动标高由外部 `interactionSource.dragged` 提供，不是组件内置字符串开关。
