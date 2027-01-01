# OutlinedIconToggleButton

[IconToggleButton 用法与交互](IconToggleButton.md) · [M3 规格](https://m3.material.io/components/icon-buttons/specs) · [C++ 声明](../../src/components/OutlinedIconToggleButton/OutlinedIconToggleButton.h) · [实现](../../src/components/IconToggleButton/IconToggleButtonBase.cpp) · [示例场景](../../tools/screenshots/IconButton/Variants.qml)

选中时去掉描边，使用 inverseSurface / inverseOnSurface；未选中恢复透明容器和轮廓。

![IconToggleButton · OutlinedIconToggleButton 的使用场景](../screenshots/IconButton/Variants.png)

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
