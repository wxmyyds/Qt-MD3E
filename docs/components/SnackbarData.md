# SnackbarData 当前消息

[组件总览](../components.md) · [概览](https://m3.material.io/components/snackbar/overview) · [指南](https://m3.material.io/components/snackbar/guidelines) · [规格](https://m3.material.io/components/snackbar/specs) · [无障碍](https://m3.material.io/components/snackbar/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/SnackbarData) · [源码](../../src/components/SnackbarData/SnackbarData.qml)

由 [SnackbarHostState](SnackbarHostState.md) 为每个请求创建，宿主通过 `snackbarData` 传给委托。Qt 用对象表示 Compose 1.5.0 的同名接口。

- `visuals`：必填的 [SnackbarVisuals](SnackbarVisuals.md)，包含本次请求的消息、操作和时长。
- `performAction()`：完成当前请求，返回 [SnackbarResult](SnackbarResult.md) 中的 ActionPerformed。
- `dismiss()`：结束当前请求，结果为 Dismissed。超时和用户关闭共用这条路径。

同一对象重复完成不会影响下一条。业务逻辑应在 showSnackbar 返回的 Promise 中处理，而不是通过观察动画状态判断结果。
