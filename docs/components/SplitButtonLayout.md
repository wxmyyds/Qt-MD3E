# SplitButtonLayout

[SplitButton 用法与交互](SplitButton.md) · [M3 规格](https://m3.material.io/components/split-button/specs) · [C++ 源码](../../src/components/SplitButtonLayout/SplitButtonLayout.cpp) · [示例场景](../../tools/screenshots/SplitButton/Variants.qml)

主段与尾段分别是必填 `Component`。按逻辑起止方向排列，默认间距 2 dp；高度取两段的较大值，额外宽度分配到主段。

![SplitButton · SplitButtonLayout 的使用场景](../screenshots/SplitButton/Variants.png)

**必填** · `Component`：`leadingButton`、`trailingButton`

**属性** · `real`：`spacing`

两个插槽使用 [SplitButtonDefaults 列出的按钮段类型](SplitButtonDefaults.md)，例如 `leadingButton: M.SplitButtonLeadingButton { … }` 和 `trailingButton: M.SplitButtonTrailingButton { … }`（`import MD3E.Components as M`）。原生布局优先保留尾段的隐式宽度；两段垂直居中，RTL 时主段在右、尾段在左。

两段分别接受键盘焦点，Tab 切换，Space 或 Enter 激活当前段。主段使用 `onClick`；尾段可用 `onClick`，也可通过 `checked` 和 `onCheckedChange` 由宿主管理展开状态。仅含图标的按钮段需提供 `Accessible.name`。
