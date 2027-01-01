# LargeFloatingActionButton

[FloatingActionButton 用法与交互](FloatingActionButton.md) · [M3 规格](https://m3.material.io/components/floating-action-button/specs) · [C++ 声明](../../src/components/LargeFloatingActionButton/LargeFloatingActionButton.h) · [共享实现](../../src/components/FloatingActionButton/FabSurfaceBase.cpp) · [示例场景](../../tools/screenshots/FloatingActionButton/Variants.qml)

大尺寸的主操作：96 dp 容器、28 dp 圆角、36 dp 图标。父项应为外部阴影保留空间。

![FloatingActionButton · LargeFloatingActionButton 的使用场景](../screenshots/FloatingActionButton/Variants.png)

**必填** · `var`：`onClick`

**默认插槽** · `content`

**属性**

- `var`：`shape`
- `color`：`containerColor`、`contentColor`
- `FloatingActionButtonElevation`：`elevation`
- `QtObject`：`interactionSource`
