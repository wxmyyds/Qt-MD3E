# CardColors 卡片颜色

[Card](Card.md) · [CardDefaults](CardDefaults.md) · [截图](../screenshots/Card/Variants.png)

`CardColors` 是卡片的颜色值对象，包含 `containerColor`、`contentColor`、`disabledContainerColor` 和 `disabledContentColor`。使用 `CardDefaults.cardColors()`、`elevatedCardColors()` 或 `outlinedCardColors()` 创建。

![卡片颜色在浅色与深色主题中的效果](../screenshots/Card/Variants.png)

`copy(overrides)` 返回新的颜色对象，不改变原对象。`Card` 默认使用 `surfaceContainerHighest`，`ElevatedCard` 使用 `surfaceContainerLow`，`OutlinedCard` 使用 `surface`。禁用状态分别使用对象中的禁用字段；组件不会把内容树整体设置为 38% 不透明度。
