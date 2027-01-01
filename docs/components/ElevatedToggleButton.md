# ElevatedToggleButton

[ToggleButton 用法与交互](ToggleButton.md) · [M3 规格](https://m3.material.io/components/buttons/specs) · [C++ 声明](../../src/components/ElevatedToggleButton/ElevatedToggleButton.h) · [实现](../../src/components/ToggleButton/ToggleButtonBase.cpp) · [示例场景](../../tools/screenshots/Button/Toggle.qml)

未选中时使用 surfaceContainerLow / primary，选中时使用 primary / onPrimary。默认保留 1 dp 静止标高，悬停抬升至 3 dp。

![ToggleButton · ElevatedToggleButton 的使用场景](../screenshots/Button/Toggle.png)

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
