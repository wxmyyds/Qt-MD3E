# ElevatedCard 抬升卡

[Card](Card.md) · [源码](../../src/components/ElevatedCard/ElevatedCard.cpp) · [截图](../screenshots/Card/Variants.png)

`ElevatedCard` 是独立公开的抬升卡类型，不使用 `variant` 字符串。接口与 [Card](Card.md) 相同，但不提供 `border`；默认底色为 `surfaceContainerLow`，静止标高为 1 dp，悬停为 3 dp，拖动为 8 dp。

![ElevatedCard](../screenshots/Card/Variants.png)

```qml
import QtQuick
import MD3E.Components as M

M.ElevatedCard {
    width: 300
    Item { implicitWidth: 268; implicitHeight: 80; Text { anchors.centerIn: parent; text: "Elevated content" } }
}
```
