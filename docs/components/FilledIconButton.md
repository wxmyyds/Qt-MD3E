# FilledIconButton

[IconButton 用法与交互](IconButton.md) · [M3 规格](https://m3.material.io/components/icon-buttons/specs) · [C++ 声明](../../src/components/FilledIconButton/FilledIconButton.h) · [实现](../../src/components/IconButton/IconButtonBase.cpp) · [示例场景](../../tools/screenshots/IconButton/Variants.qml)

高强调图标操作，使用 primary / onPrimary。图标没有文字标签，要设置动作名称 `Accessible.name`。

![IconButton · FilledIconButton 的使用场景](../screenshots/IconButton/Variants.png)

**必填** · `var`：`onClick`

**默认插槽** · `content`

**属性**

- `var`：`shape`、`border`
- `IconButtonShapes`：`shapes`
- `IconButtonColors`：`colors`
- `QtObject`：`interactionSource`
- `size`：`containerSize`
