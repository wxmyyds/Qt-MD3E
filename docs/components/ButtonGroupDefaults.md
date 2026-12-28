# ButtonGroupDefaults

[ButtonGroup 用法与交互](ButtonGroup.md) · [M3 规格](https://m3.material.io/components/button-groups/specs) · [QML 源码](../../src/components/ButtonGroupDefaults/ButtonGroupDefaults.qml) · [示例场景](../../tools/screenshots/ButtonGroup/Layouts.qml)

标准组默认扩展比例 0.15，S 档间距 12 dp。连接组使用 2 dp 间距和分别面向首项、中间项、末项的形状工厂。

![ButtonGroup · ButtonGroupDefaults 的使用场景](../screenshots/ButtonGroup/Layouts.png)

**只读**

- `real`：`expandedRatio`、`betweenSpace`、`connectedSpaceBetween`
- `var`：`horizontalArrangement`、`connectedSpaceBetweenArrangement`、`connectedLeadingButtonPressShape`、`connectedMiddleButtonPressShape`、`connectedTrailingButtonPressShape`

**工厂与方法** · `connectedLeadingButtonShapes(overrides)`、`connectedMiddleButtonShapes(overrides)`、`connectedTrailingButtonShapes(overrides)`、`spacingFor(buttonSize)`

**内联类型** · `OverflowIndicator`
