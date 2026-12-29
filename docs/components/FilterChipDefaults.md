# FilterChipDefaults

[FilterChip](FilterChip.md) · [ElevatedFilterChip](ElevatedFilterChip.md) · [ChipShapes](ChipShapes.md) · [截图](../screenshots/Chip/Variants.png)

`FilterChipDefaults` 是单例，提供 `shapes()`、`tonalFilterChipColors()`、`tonalElevatedFilterChipColors()`、`filterChipColors()`、`elevatedFilterChipColors()`、`filterChipElevation()`、`elevatedFilterChipElevation()` 和 `filterChipBorder(enabled, selected, ...)`。

`contentPadding` 水平两侧各 8 dp。`horizontalArrangement(hasLeadingIcon, hasTrailingIcon)` 在有图标的一侧使用 4 dp，缺少图标的一侧补 8 dp；也可用 `horizontalArrangement(spacing)` 指定相同间距。默认使用 tonal 工厂，未选中图标与标签同色。

![筛选标签变体](../screenshots/Chip/Variants.png)

默认容器高度 32 dp、图标 18 dp。普通筛选标签未选中透明并带 1 dp `outlineVariant` 描边；抬升筛选标签使用 `surfaceContainerLow` 和相应标高。工厂返回值对象，可通过 overrides 覆盖颜色、形状或标高。
