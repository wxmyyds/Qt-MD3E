# SplitButtonDefaults

[SplitButton 用法与交互](SplitButton.md) · [M3 规格](https://m3.material.io/components/split-button/specs) · [C++ 默认值](../../src/components/SplitButtonDefaults/SplitButtonDefaults.cpp) · [按钮段实现](../../src/components/SplitButtonDefaults/SplitButtonSegment.cpp) · [示例场景](../../tools/screenshots/SplitButton/Sizes.qml)

`SplitButtonDefaults` 是默认值单例。[SplitButtonLayout](SplitButtonLayout.md) 的两个插槽直接使用下列公开类型。两段传相同的 `minContainerHeight`，主段内距随尺寸变化，尾段由最小宽度与光学居中控制。

![SplitButton · SplitButtonDefaults 的使用场景](../screenshots/SplitButton/Sizes.png)

**只读** · `real`：`spacing`、`leadingIconSize`、`trailingIconSize`、`extraSmallContainerHeight`、`smallContainerHeight`、`mediumContainerHeight`、`largeContainerHeight`、`extraLargeContainerHeight`

**工厂与方法** · `shapes(overrides)`、`leadingButtonShapesFor(height)`、`trailingButtonShapesFor(height)`、`leadingButtonContentPaddingFor(height)`、`trailingButtonContentPaddingFor(height)`、`leadingButtonIconSizeFor(height)`、`trailingButtonIconSizeFor(height)`、`trailingButtonWidthFor(height)`

高度参数省略时使用 `smallContainerHeight`。形状工厂每次返回独立的 [SplitButtonShapes](SplitButtonShapes.md)，支持分别覆盖常态、按下和选中形状。

| 变体 | 主段 | 尾段 |
| --- | --- | --- |
| 填充 | `SplitButtonLeadingButton` | `SplitButtonTrailingButton` |
| 色调 | `SplitButtonTonalLeadingButton` | `SplitButtonTonalTrailingButton` |
| 描边 | `SplitButtonOutlinedLeadingButton` | `SplitButtonOutlinedTrailingButton` |
| 抬升 | `SplitButtonElevatedLeadingButton` | `SplitButtonElevatedTrailingButton` |

各段使用对应 [Button](Button.md) 的配色和标高；描边段默认没有阴影，抬升段静止时保留阴影。按住任一段时只改变该段接缝侧圆角。受控尾段选中后默认变为全圆角，叠加 10% 内容色；禁用时隐藏该叠层并停止涟漪。
