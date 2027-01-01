# FilledTonalIconButton

[IconButton 用法与交互](IconButton.md) · [M3 规格](https://m3.material.io/components/icon-buttons/specs) · [C++ 声明](../../src/components/FilledTonalIconButton/FilledTonalIconButton.h) · [实现](../../src/components/IconButton/IconButtonBase.cpp) · [示例场景](../../tools/screenshots/IconButton/Variants.qml)

使用 secondaryContainer / onSecondaryContainer 表示中等强调操作。宽容器可用 `IconButtonDefaults.smallContainerSize(M.IconButtonDefaults.Wide)`。

![IconButton · FilledTonalIconButton 的使用场景](../screenshots/IconButton/Variants.png)

**必填** · `var`：`onClick`

**默认插槽** · `content`

**属性**

- `var`：`shape`、`border`
- `IconButtonShapes`：`shapes`
- `IconButtonColors`：`colors`
- `QtObject`：`interactionSource`
- `size`：`containerSize`
