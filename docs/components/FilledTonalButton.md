# FilledTonalButton

[Button 用法与交互](Button.md) · [M3 规格](https://m3.material.io/components/buttons/specs) · [C++ 声明](../../src/components/FilledTonalButton/FilledTonalButton.h) · [实现](../../src/components/Button/ButtonBase.cpp) · [示例场景](../../tools/screenshots/Button/Variants.qml)

中等强调操作，默认 secondaryContainer 背景、onSecondaryContainer 内容；禁用填充为 12% onSurface。

![Button · FilledTonalButton 的使用场景](../screenshots/Button/Variants.png)

**必填** · `var`：`onClick`

**默认插槽** · `content`

**属性**

- `var`：`shape`、`border`、`contentPadding`
- `ButtonShapes`：`shapes`
- `ButtonColors`：`colors`
- `ButtonElevation`：`elevation`
- `QtObject`：`interactionSource`
- `real`：`minContainerWidth`、`minContainerHeight`
