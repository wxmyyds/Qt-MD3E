# FilledTonalIconToggleButton

[IconToggleButton 用法与交互](IconToggleButton.md) · [M3 规格](https://m3.material.io/components/icon-buttons/specs) · [C++ 声明](../../src/components/FilledTonalIconToggleButton/FilledTonalIconToggleButton.h) · [实现](../../src/components/IconToggleButton/IconToggleButtonBase.cpp) · [示例场景](../../tools/screenshots/IconButton/Variants.qml)

未选中为 secondaryContainer，选中为 secondary；在工具栏中可以接受宿主提供的上下文颜色。

![IconToggleButton · FilledTonalIconToggleButton 的使用场景](../screenshots/IconButton/Variants.png)

**必填**

- `bool`：`checked`
- `var`：`onCheckedChange`

**默认插槽** · `content`

**属性**

- `var`：`shape`、`border`
- `IconToggleButtonShapes`：`shapes`
- `IconToggleButtonColors`：`colors`
- `QtObject`：`interactionSource`
- `size`：`containerSize`
