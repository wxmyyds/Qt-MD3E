# VerticalDivider

[Divider](Divider.md) · [源码](../../src/components/VerticalDivider/VerticalDivider.qml) · [截图](../screenshots/Divider/Orientations.png)

`VerticalDivider` 是 1 dp 宽的装饰性竖线，默认 `color: DividerDefaults.color`（`outlineVariant`），默认 `Layout.fillHeight: true`。高度由父布局、锚点或显式 `height` 决定。

![VerticalDivider](../screenshots/Divider/Orientations.png)

公开属性：`thickness`、`color`。它不接收输入，不参与 Tab，不包含 `orientation`、`startInset` 或 `endInset`；需要缩进时请调整外层项的 `x`、`y` 和尺寸。
