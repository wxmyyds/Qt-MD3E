# ToggleFloatingActionButtonDefaults

[FloatingActionButtonMenu 用法与交互](FloatingActionButtonMenu.md) · [M3 规格](https://m3.material.io/components/fab-menu/specs) · [C++ 源码](../../src/components/ToggleFloatingActionButtonDefaults/ToggleFloatingActionButtonDefaults.cpp) · [示例场景](../../tools/screenshots/FloatingActionButtonMenu/Variants.qml)

为可切换 FAB 构造插值函数。中、大尺寸入口应同时设置各自的 `containerSize`、`containerCornerRadius` 和 `iconSize` 工厂。结束时为直径 56 dp 的圆和 20 dp 图标。

![FloatingActionButtonMenu · ToggleFloatingActionButtonDefaults 的使用场景](../screenshots/FloatingActionButtonMenu/Variants.png)

**工厂与方法** · `containerColor(initialColor, finalColor)`、`iconColor(initialColor, finalColor)`、`containerSize(initialSize, finalSize)`、`containerSizeMedium()`、`containerSizeLarge()`、`containerCornerRadius(initialRadius, finalRadius)`、`containerCornerRadiusMedium()`、`containerCornerRadiusLarge()`、`iconSize(initialSize, finalSize)`、`iconSizeMedium()`、`iconSizeLarge()`
