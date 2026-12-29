# HorizontalDivider

[Divider](Divider.md) · [源码](../../src/components/HorizontalDivider/HorizontalDivider.qml) · [截图](../screenshots/Divider/Orientations.png)

`HorizontalDivider` 是 1 dp 高的装饰性横线，默认 `color: DividerDefaults.color`（`outlineVariant`），默认 `Layout.fillWidth: true`。组件不提供方向属性；宽度由父布局、锚点或显式 `width` 决定。在 Qt Quick 布局内，分隔线填满分配的宽度，但不参与决定菜单等容器的首选宽度，对应 [Compose `HorizontalDivider`](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary#HorizontalDivider(androidx.compose.ui.Modifier,androidx.compose.ui.unit.Dp,androidx.compose.ui.graphics.Color)) 的 `fillMaxWidth()`。

![HorizontalDivider](../screenshots/Divider/Orientations.png)

公开属性：`thickness`、`color`。缩进和上下间距由调用方布局表达，不在组件内设置触控目标或无障碍语义。
