# RichTooltip

[Tooltip 用法与交互](Tooltip.md) · [M3 规格](https://m3.material.io/components/tooltips/specs) · [C++ 源码](../../src/components/RichTooltip/RichTooltip.cpp) · [示例场景](../../tools/screenshots/Tooltip/Variants.qml)

在正文外可加入标题和操作。`action` 使用可聚焦按钮时，建议搭配常驻 `TooltipState` 并在回调中关闭提示。

![Tooltip · RichTooltip 的使用场景](../screenshots/Tooltip/Variants.png)

**属性**

- `Component`：`title`、`action`、`text`
- `bool`：`caretEnabled`
- `size`：`caretSize`
- `real`：`maxWidth`、`shape`、`tonalElevation`、`shadowElevation`
- `RichTooltipColors`：`colors`
