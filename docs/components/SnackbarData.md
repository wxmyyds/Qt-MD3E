# SnackbarData 当前消息

[组件总览](../components.md) · [Snackbar](Snackbar.md) · [SnackbarHostState](SnackbarHostState.md) · [SnackbarVisuals](SnackbarVisuals.md) · 官方 [SnackbarData](https://developer.android.com/reference/kotlin/androidx/compose/material3/SnackbarData)

![消息条与操作示例](../screenshots/Snackbar/Variants.png)

`SnackbarHostState` 为每条排队消息创建一个 `SnackbarData`，并把它注入 Host 的 Snackbar 委托。

| 属性/方法 | 说明 |
| --- | --- |
| `visuals` | 必填的 `SnackbarVisuals`，包含正文、操作标签、关闭按钮开关和时长。 |
| `performAction()` | 以 `SnackbarResult.ActionPerformed` 完成当前请求。 |
| `dismiss()` | 以 `SnackbarResult.Dismissed` 完成当前请求；超时和关闭按钮也走此路径。 |

重复完成同一对象不会重复推进队列。业务结果应处理 `showSnackbar()` 返回的 Promise，不要依赖动画或 `currentSnackbarData` 的瞬时变化。

源码：[`SnackbarData.cpp`](../../src/components/SnackbarData/SnackbarData.cpp)。
