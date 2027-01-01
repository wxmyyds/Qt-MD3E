# ButtonDefaults

[Button 用法与交互](Button.md) · [M3 规格](https://m3.material.io/components/buttons/specs) · [C++ 源码](../../src/components/ButtonDefaults/ButtonDefaults.cpp) · [示例场景](../../tools/screenshots/Button/Sizes.qml)

五档尺寸、内容内距、排版、形状、颜色和标高工厂。以 `minHeight` 作为 S 档高度。自定义高度时，用同一高度取得形状、图标、内距和文字样式。

![Button · ButtonDefaults 的使用场景](../screenshots/Button/Sizes.png)

**只读**

- `real`：`minWidth`、`minHeight`、`extraSmallContainerHeight`、`mediumContainerHeight`、`largeContainerHeight`、`extraLargeContainerHeight`、`iconSize`、`extraSmallIconSize`、`smallIconSize`、`mediumIconSize`、`largeIconSize`、`extraLargeIconSize`、`extraSmallIconSpacing`、`iconSpacing`、`mediumIconSpacing`、`largeIconSpacing`、`extraLargeIconSpacing`、`shape`、`elevatedShape`、`filledTonalShape`、`outlinedShape`、`textShape`、`squareShape`、`extraSmallPressedShape`、`pressedShape`、`mediumPressedShape`、`largePressedShape`、`extraLargePressedShape`
- `var`：`contentPadding`、`buttonWithIconContentPadding`、`textButtonContentPadding`、`textButtonWithIconContentPadding`、`extraSmallContentPadding`、`smallContentPadding`、`mediumContentPadding`、`largeContentPadding`、`extraLargeContentPadding`

**工厂与方法** · `shapes(overrides)`、`shapesFor(height)`、`squareShapesFor(height)`、`contentPaddingFor(buttonHeight, hasStartIcon, hasEndIcon)`、`iconSizeFor(height)`、`iconSpacingFor(height)`、`textStyleFor(height)`、`outlineWidthFor(height)`、`buttonColors(overrides)`、`elevatedButtonColors(overrides)`、`filledTonalButtonColors(overrides)`、`outlinedButtonColors(overrides)`、`textButtonColors(overrides)`、`buttonElevation(overrides)`、`elevatedButtonElevation(overrides)`、`filledTonalButtonElevation(overrides)`、`outlinedButtonBorder(enabled, height)`
