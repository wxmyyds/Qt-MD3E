# OutlinedCard 描边卡

[Card](Card.md) · [源码](../../src/components/OutlinedCard/OutlinedCard.qml) · [截图](../screenshots/Card/Variants.png)

`OutlinedCard` 是独立公开的描边卡类型。默认底色为 `surface`，`border` 为 1 dp `outlineVariant`，形状为 12 dp。可用 `border: { width: 1, color: ... }` 覆盖。

![OutlinedCard](../screenshots/Card/Variants.png)

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Theme

M.OutlinedCard {
    width: 300
    border: ({ width: 1, color: Theme.colors.outline })
    Item { implicitWidth: 268; implicitHeight: 80; Text { anchors.centerIn: parent; text: "Outlined content" } }
}
```
