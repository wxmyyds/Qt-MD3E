# SnackbarResult 消息处理结果

[组件总览](../components.md) · [概览](https://m3.material.io/components/snackbar/overview) · [指南](https://m3.material.io/components/snackbar/guidelines) · [规格](https://m3.material.io/components/snackbar/specs) · [无障碍](https://m3.material.io/components/snackbar/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/SnackbarResult) · [源码](../../src/components/SnackbarResult/SnackbarResult.qml)

[SnackbarHostState.showSnackbar](SnackbarHostState.md) 返回的 Promise 以以下枚举之一完成，每个请求只完成一次：

- `M.SnackbarResult.Dismissed`：自动超时、关闭按钮、焦点在消息条中按 Esc 或程序调用 dismiss()。
- `M.SnackbarResult.ActionPerformed`：按下文字操作按钮或调用 performAction()。例如只在这个结果下撤销归档。
