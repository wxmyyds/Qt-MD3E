# TooltipDefaults

[Tooltip 用法与交互](Tooltip.md) · [M3 规格](https://m3.material.io/components/tooltips/specs) · [C++ 声明](../../src/components/TooltipDefaults/TooltipDefaults.h) · [实现](../../src/components/TooltipDefaults/TooltipDefaults.cpp) · [示例场景](../../tools/screenshots/Tooltip/Variants.qml)

提供两种提示的宽度上限、容器形状、颜色以及指示三角尺寸。`spacingBetweenTooltipAndAnchor` 是气泡与锚点之间的距离。

![Tooltip · TooltipDefaults 的使用场景](../screenshots/Tooltip/Variants.png)

**只读**

- `size`：`caretSize`
- `real`：`plainTooltipMaxWidth`、`plainTooltipContainerShape`、`richTooltipMaxWidth`、`richTooltipContainerShape`、`spacingBetweenTooltipAndAnchor`
- `color`：`plainTooltipContainerColor`、`plainTooltipContentColor`

**工厂与方法** · `richTooltipColors(overrides)`
