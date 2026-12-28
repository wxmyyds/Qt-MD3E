# SnackbarDuration 显示时长

[组件总览](../components.md) · [Snackbar](Snackbar.md) · [SnackbarHostState](SnackbarHostState.md) · 官方 [SnackbarDuration](https://developer.android.com/reference/kotlin/androidx/compose/material3/SnackbarDuration)

![消息条与操作示例](../screenshots/Snackbar/Variants.png)

`SnackbarHost` 在消息真正呈现后开始计时，排队等待不消耗显示时长。

| 枚举 | 行为 |
| --- | --- |
| `M.SnackbarDuration.Short` | 4 秒；无操作消息默认使用。 |
| `M.SnackbarDuration.Long` | 10 秒。 |
| `M.SnackbarDuration.Indefinite` | 不自动消失；有操作消息默认使用，应用应提供关闭入口。 |

Qt 端采用固定时长，不调用 Android 平台的推荐无障碍超时服务。源码：[`SnackbarDuration.qml`](../../src/components/SnackbarDuration/SnackbarDuration.qml)。
