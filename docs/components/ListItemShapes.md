# ListItemShapes 列表项形状

[ListItem](ListItem.md) · [ListItemDefaults](ListItemDefaults.md) · [截图](../screenshots/List/Variants.png)

`ListItemShapes` 保存 `shape`、`selectedShape`、`pressedShape`、`focusedShape`、`hoveredShape` 和 `draggedShape`，并提供 `resolve(interactive, enabled, selected, hovered, focused, pressed, dragged)` 与 `copy(overrides)`。

![ListItem 形状状态](../screenshots/List/Variants.png)

默认静止 4 dp、悬停 12 dp、按下/聚焦/选中/拖动 16 dp；分段外角由 `ListItemDefaults.segmentedShapes()` 合成。
