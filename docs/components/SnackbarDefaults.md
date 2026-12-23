# SnackbarDefaults 消息条默认值

[组件总览](../components.md) · [概览](https://m3.material.io/components/snackbar/overview) · [指南](https://m3.material.io/components/snackbar/guidelines) · [规格](https://m3.material.io/components/snackbar/specs) · [无障碍](https://m3.material.io/components/snackbar/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/SnackbarDefaults) · [源码](../../src/components/SnackbarDefaults/SnackbarDefaults.qml)

通过 `M.SnackbarDefaults` 直接读取。数值来自 [Appearance.snackbar](../../src/theme/Appearance.qml)。覆盖单个实例时使用 [Snackbar](Snackbar.md) 的对应属性。

| 只读属性 | 默认值 |
| --- | --- |
| `shape` | 4 dp，Qt 使用圆角半径表达形状 |
| `color` | inverseSurface，对应 containerColor |
| `contentColor` | inverseOnSurface |
| `actionColor`、`actionContentColor` | inversePrimary |
| `dismissActionContentColor` | inverseOnSurface |
