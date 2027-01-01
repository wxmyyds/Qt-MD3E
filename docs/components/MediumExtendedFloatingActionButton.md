# MediumExtendedFloatingActionButton

[ExtendedFloatingActionButton 用法与交互](ExtendedFloatingActionButton.md) · [M3 规格](https://m3.material.io/components/extended-fab/specs) · [C++ 声明](../../src/components/MediumExtendedFloatingActionButton/MediumExtendedFloatingActionButton.h) · [共享实现](../../src/components/ExtendedFloatingActionButton/ExtendedFabBase.cpp) · [示例场景](../../tools/screenshots/ExtendedFloatingActionButton/Variants.qml)

高度 80 dp、圆角 20 dp、图标 28 dp、间距 12 dp。使用 titleLarge 和两侧各 26 dp 内距。

![ExtendedFloatingActionButton · MediumExtendedFloatingActionButton 的使用场景](../screenshots/ExtendedFloatingActionButton/Variants.png)

**必填** · `var`：`onClick`

**默认插槽** · `content`

**属性**

- `Component`：`text`、`icon`
- `bool`：`expanded`
- `var`：`shape`
- `color`：`containerColor`、`contentColor`
- `FloatingActionButtonElevation`：`elevation`
- `QtObject`：`interactionSource`
