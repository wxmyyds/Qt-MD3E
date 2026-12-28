# PlainTooltip

[Tooltip 用法与交互](Tooltip.md) · [M3 规格](https://m3.material.io/components/tooltips/specs) · [QML 源码](../../src/components/PlainTooltip/PlainTooltip.qml) · [示例场景](../../tools/screenshots/Tooltip/Variants.qml)

显示简短的操作名或说明，默认 inverseSurface / inverseOnSurface。最大宽度可调，文字超出时换行，`caretEnabled` 控制指向锚点的小三角。

![Tooltip · PlainTooltip 的使用场景](../screenshots/Tooltip/Variants.png)

**属性**

- `bool`：`caretEnabled`
- `size`：`caretSize`
- `real`：`maxWidth`、`shape`、`tonalElevation`、`shadowElevation`
- `color`：`contentColor`、`containerColor`
- `Component`：`content`
