# SnackbarDuration 显示时长

[组件总览](../components.md) · [概览](https://m3.material.io/components/snackbar/overview) · [指南](https://m3.material.io/components/snackbar/guidelines) · [规格](https://m3.material.io/components/snackbar/specs) · [无障碍](https://m3.material.io/components/snackbar/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/SnackbarDuration) · [源码](../../src/components/SnackbarDuration/SnackbarDuration.qml)

[SnackbarHost](SnackbarHost.md) 按 Compose Material 3 1.5.0 的时长计时，队列等待不消耗显示时间。

| 枚举 | 行为 |
| --- | --- |
| `M.SnackbarDuration.Short` | 4 秒，无操作时默认 |
| `M.SnackbarDuration.Long` | 10 秒 |
| `M.SnackbarDuration.Indefinite` | 不自动消失，有操作时默认，建议提供关闭按钮 |

Qt 端使用固定时长，不调用 Android 平台的无障碍超时推荐服务。需要用户操作的消息应选择常驻。
