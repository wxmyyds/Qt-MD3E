# SnackbarResult 消息处理结果

[组件总览](../components.md) · [Snackbar](Snackbar.md) · [SnackbarHostState](SnackbarHostState.md) · 官方 [SnackbarResult](https://developer.android.com/reference/kotlin/androidx/compose/material3/SnackbarResult)

![消息条与操作示例](../screenshots/Snackbar/Variants.png)

`SnackbarHostState.showSnackbar()` 返回的 Promise 以以下枚举之一完成：

- `M.SnackbarResult.Dismissed`：自动超时、关闭按钮、Esc 或程序调用 `dismiss()`。
- `M.SnackbarResult.ActionPerformed`：按下文字操作按钮或调用 `performAction()`。

每个 `SnackbarData` 只完成一次。源码：[`SnackbarResult.qml`](../../src/components/SnackbarResult/SnackbarResult.qml)。
