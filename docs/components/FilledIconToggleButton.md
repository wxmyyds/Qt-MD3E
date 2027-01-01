# FilledIconToggleButton

[IconToggleButton 用法与交互](IconToggleButton.md) · [M3 规格](https://m3.material.io/components/icon-buttons/specs) · [C++ 声明](../../src/components/FilledIconToggleButton/FilledIconToggleButton.h) · [实现](../../src/components/IconToggleButton/IconToggleButtonBase.cpp) · [示例场景](../../tools/screenshots/IconButton/Variants.qml)

从 surfaceContainer / onSurfaceVariant 切换为 primary / onPrimary。图标可以通过 `fill` 强化选中反馈。

![IconToggleButton · FilledIconToggleButton 的使用场景](../screenshots/IconButton/Variants.png)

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
