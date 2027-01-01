# IconButtonDefaults

[IconButton 用法与交互](IconButton.md) · [M3 规格](https://m3.material.io/components/icon-buttons/specs) · [C++ 源码](../../src/components/IconButtonDefaults/IconButtonDefaults.cpp) · [示例场景](../../tools/screenshots/IconButton/Sizes.qml)

提供五种容器尺寸和 Narrow、Uniform、Wide 三种宽度。普通按钮使用 `shapesFor`，切换按钮使用 `toggleableShapesFor`；默认宽度 Uniform。

![IconButton · IconButtonDefaults 的使用场景](../screenshots/IconButton/Sizes.png)

可选值：`Narrow`、`Uniform`、`Wide`。

**只读** · `real`：`extraSmallIconSize`、`smallIconSize`、`mediumIconSize`、`largeIconSize`、`extraLargeIconSize`、`standardShape`、`filledShape`、`filledTonalShape`、`outlinedShape`、`extraSmallRoundShape`、`smallRoundShape`、`mediumRoundShape`、`largeRoundShape`、`extraLargeRoundShape`、`extraSmallSquareShape`、`smallSquareShape`、`mediumSquareShape`、`largeSquareShape`、`extraLargeSquareShape`、`extraSmallPressedShape`、`smallPressedShape`、`mediumPressedShape`、`largePressedShape`、`extraLargePressedShape`、`extraSmallSelectedRoundShape`、`smallSelectedRoundShape`、`mediumSelectedRoundShape`、`largeSelectedRoundShape`、`extraLargeSelectedRoundShape`、`extraSmallSelectedSquareShape`、`smallSelectedSquareShape`、`mediumSelectedSquareShape`、`largeSelectedSquareShape`、`extraLargeSelectedSquareShape`

**工厂与方法** · `extraSmallContainerSize(opt)`、`smallContainerSize(opt)`、`mediumContainerSize(opt)`、`largeContainerSize(opt)`、`extraLargeContainerSize(opt)`、`iconSizeFor(height)`、`outlineWidthFor(height)`、`shapes(overrides)`、`shapesFor(height, square)`、`toggleableShapes(overrides)`、`toggleableShapesFor(height, square)`、`iconButtonColors(overrides)`、`iconButtonVibrantColors(overrides)`、`filledIconButtonColors(overrides)`、`filledTonalIconButtonColors(overrides)`、`outlinedIconButtonColors(overrides)`、`iconToggleButtonColors(overrides)`、`iconToggleButtonVibrantColors(overrides)`、`filledIconToggleButtonColors(overrides)`、`filledTonalIconToggleButtonColors(overrides)`、`outlinedIconToggleButtonColors(overrides)`、`outlinedIconToggleButtonVibrantColors(overrides)`、`outlinedIconButtonBorder(enabled, height)`、`outlinedIconToggleButtonBorder(enabled, checked, height)`、`outlinedIconToggleButtonVibrantBorder(enabled, checked, height)`
