# SnackbarDefaults 消息条默认值

[组件总览](../components.md) · [Snackbar](Snackbar.md) · 官方 [SnackbarDefaults](https://developer.android.com/reference/kotlin/androidx/compose/material3/SnackbarDefaults)

![消息条与操作示例](../screenshots/Snackbar/Variants.png)

`M.SnackbarDefaults` 是单例，数值来自 `Appearance.snackbar`。覆盖单个消息条时使用 [Snackbar](Snackbar.md) 的对应属性。

| 只读属性 | 默认角色 |
| --- | --- |
| `shape` | 4dp，小圆角。 |
| `color` | `inverseSurface`。 |
| `contentColor` | `inverseOnSurface`。 |
| `actionColor`、`actionContentColor` | `inversePrimary`。 |
| `dismissActionContentColor` | `inverseOnSurface`。 |

源码：[`SnackbarDefaults.qml`](../../src/components/SnackbarDefaults/SnackbarDefaults.qml)。
