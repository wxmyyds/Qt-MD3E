# TooltipBox

[Tooltip 用法与交互](Tooltip.md) · [M3 规格](https://m3.material.io/components/tooltips/specs) · [QML 源码](../../src/components/TooltipBox/TooltipBox.qml) · [示例场景](../../tools/screenshots/Tooltip/Variants.qml)

以默认内容为锚点，通过必填 `tooltip` 插槽加载提示。可用 `state` 显式控制显示，`enableUserInput` 控制自动触发；带操作的内容应能取得焦点。

![Tooltip · TooltipBox 的使用场景](../screenshots/Tooltip/Variants.png)

**必填** · `Component`：`tooltip`

**默认插槽** · `content`

**属性**

- `int`：`positioning`
- `real`：`spacingBetweenTooltipAndAnchor`
- `TooltipState`：`state`
- `bool`：`focusable`、`enableUserInput`、`hasAction`
