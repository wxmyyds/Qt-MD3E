# OutlinedToggleButton

[ToggleButton 用法与交互](ToggleButton.md) · [M3 规格](https://m3.material.io/components/buttons/specs) · [C++ 声明](../../src/components/OutlinedToggleButton/OutlinedToggleButton.h) · [实现](../../src/components/ToggleButton/ToggleButtonBase.cpp) · [示例场景](../../tools/screenshots/Button/Toggle.qml)

未选中时带描边，选中时切换到 inverseSurface / inverseOnSurface 并取消描边。两个状态均不绘制阴影。

![ToggleButton · OutlinedToggleButton 的使用场景](../screenshots/Button/Toggle.png)

**必填**

- `bool`：`checked`
- `var`：`onCheckedChange`

**默认插槽** · `content`

**属性**

- `real`：`buttonSize`
- `Component`：`icon`
- `ToggleButtonShapes`：`shapes`
- `ToggleButtonColors`：`colors`
- `ToggleButtonElevation`：`elevation`
- `var`：`border`、`contentPadding`
- `QtObject`：`interactionSource`
