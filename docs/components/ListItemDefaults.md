# ListItemDefaults 列表项默认值

[ListItem](ListItem.md) · [SegmentedListItem](SegmentedListItem.md) · [截图](../screenshots/List/Variants.png)

`ListItemDefaults` 是单例，提供 `contentPadding`（16/10/16/10 dp）、`segmentedGap`（2 dp）、`containerColor`、`contentColor`，以及 `colors()`、`segmentedColors()`、`shapes()`、`segmentedShapes(index, count, defaultShapes)`、`elevation()` 和 `verticalAlignment()` 工厂。

![列表项变体](../screenshots/List/Variants.png)

`segmentedShapes` 根据索引把分段外侧角设为 16 dp、内侧角设为 4 dp；`elevation()` 默认静止 0、拖动 8 dp。工厂的 overrides 是 QML 对象字面量，不修改单例。
