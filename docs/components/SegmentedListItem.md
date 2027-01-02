# SegmentedListItem 分段列表项

[ListItem](ListItem.md) · [源码](../../src/components/SegmentedListItem/SegmentedListItem.cpp) · [截图](../screenshots/List/Variants.png)

`SegmentedListItem` 是分段列表中的独立条目。`shapes` 为必填 `ListItemShapes`，通常由 `ListItemDefaults.segmentedShapes(index, count)` 创建；默认颜色来自 `segmentedColors()`。

![分段列表项](../screenshots/List/Variants.png)

它支持与 [ListItem](ListItem.md) 相同的 `content`、前后插槽、`onClick`、`selected`、`checked` 和回调属性。父布局负责以 `ListItemDefaults.segmentedGap`（2 dp）分隔条目。[展开分组](List.md#展开与收起)时，父项和每个子项都是独立条目，按组内位置和数量调用 `segmentedShapes(index, count)`。
