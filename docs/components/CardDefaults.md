# CardDefaults 卡片默认值

[Card](Card.md) · [CardColors](CardColors.md) · [CardElevation](CardElevation.md) · [截图](../screenshots/Card/Variants.png)

`CardDefaults` 是 QML 单例，对应 Compose Material 3 `CardDefaults`。它只创建值对象，不创建输入或视觉内容。

![卡片变体](../screenshots/Card/Variants.png)

## 属性与工厂

- `shape`、`elevatedShape`、`outlinedShape`：默认均为 12 dp。
- `cardColors(overrides)`、`elevatedCardColors(overrides)`、`outlinedCardColors(overrides)`：返回 [CardColors](CardColors.md)。
- `cardElevation(overrides)`、`elevatedCardElevation(overrides)`、`outlinedCardElevation(overrides)`：返回 [CardElevation](CardElevation.md)。
- `outlinedCardBorder(enabled = true)`：返回 `{ width, color }`，启用时为 1 dp `outlineVariant`。

QML 用对象字面量传递 Compose 的命名参数：

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Theme

M.Card {
    colors: M.CardDefaults.cardColors({ contentColor: Theme.colors.primary })
    elevation: M.CardDefaults.cardElevation({ hoveredElevation: 2 })
}
```

工厂每次返回独立对象；不会修改单例或其他卡片。禁用颜色的合成遵循当前项目的主题实现。
