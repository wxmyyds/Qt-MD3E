# SplitButtonLayout

[SplitButton 用法与交互](SplitButton.md) · [M3 规格](https://m3.material.io/components/split-button/specs) · [QML 源码](../../src/components/SplitButtonLayout/SplitButtonLayout.qml) · [示例场景](../../tools/screenshots/SplitButton/Variants.qml)

主段与尾段分别是必填 `Component`。按逻辑起止方向排列，默认间距 2 dp；高度取两段的较大值，额外宽度分配到主段。

![SplitButton · SplitButtonLayout 的使用场景](../screenshots/SplitButton/Variants.png)

**必填** · `Component`：`leadingButton`、`trailingButton`

**属性** · `real`：`spacing`
