# OutlinedIconButton

[IconButton 用法与交互](IconButton.md) · [M3 规格](https://m3.material.io/components/icon-buttons/specs) · [C++ 声明](../../src/components/OutlinedIconButton/OutlinedIconButton.h) · [实现](../../src/components/IconButton/IconButtonBase.cpp) · [示例场景](../../tools/screenshots/IconButton/Variants.qml)

透明容器搭配 outlineVariant 描边。描边宽度随容器高度变化，禁用时保留低对比度边界。

![IconButton · OutlinedIconButton 的使用场景](../screenshots/IconButton/Variants.png)

**必填** · `var`：`onClick`

**默认插槽** · `content`

**属性**

- `var`：`shape`、`border`
- `IconButtonShapes`：`shapes`
- `IconButtonColors`：`colors`
- `QtObject`：`interactionSource`
- `size`：`containerSize`
