# SplitButtonDefaults

[SplitButton 用法与交互](SplitButton.md) · [M3 规格](https://m3.material.io/components/split-button/specs) · [QML 源码](../../src/components/SplitButtonDefaults/SplitButtonDefaults.qml) · [示例场景](../../tools/screenshots/SplitButton/Sizes.qml)

一对主、尾段使用同一前缀选择配色。两段传相同的 `minContainerHeight`，主段内距随尺寸变化，尾段由最小宽度与光学居中控制。

![SplitButton · SplitButtonDefaults 的使用场景](../screenshots/SplitButton/Sizes.png)

**只读** · `real`：`spacing`、`leadingIconSize`、`trailingIconSize`、`extraSmallContainerHeight`、`smallContainerHeight`、`mediumContainerHeight`、`largeContainerHeight`、`extraLargeContainerHeight`

**工厂与方法** · `shapes(overrides)`、`leadingButtonShapesFor(height)`、`trailingButtonShapesFor(height)`、`leadingButtonContentPaddingFor(height)`、`trailingButtonContentPaddingFor(height)`、`leadingButtonIconSizeFor(height)`、`trailingButtonIconSizeFor(height)`、`trailingButtonWidthFor(height)`

**内联类型** · `LeadingButton`、`TrailingButton`、`TonalLeadingButton`、`TonalTrailingButton`、`OutlinedLeadingButton`、`OutlinedTrailingButton`、`ElevatedLeadingButton`、`ElevatedTrailingButton`
