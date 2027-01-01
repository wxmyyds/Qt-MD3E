# SnackbarVisuals 消息描述

[组件总览](../components.md) · [Snackbar](Snackbar.md) · [SnackbarHostState](SnackbarHostState.md) · [SnackbarDuration](SnackbarDuration.md) · 官方 [SnackbarVisuals](https://developer.android.com/reference/kotlin/androidx/compose/material3/SnackbarVisuals)

![消息条与操作示例](../screenshots/Snackbar/Variants.png)

`SnackbarVisuals` 是可传给 `SnackbarHostState.showSnackbar()` 的声明式消息对象。

```qml
import QtQuick
import MD3E.Components as M

M.SnackbarVisuals {
    message: qsTr("Message sent")
    actionLabel: qsTr("View")
    withDismissAction: true
    duration: M.SnackbarDuration.Indefinite
}
```

- `message: string` 必填，作为纯文本显示并参与无障碍播报。
- `actionLabel: string | null` 默认 null；提供后必须为非空单行标签。
- `withDismissAction: bool` 默认 false，独立控制默认关闭按钮。
- `duration: int` 默认按是否有操作推导为 Short 或 Indefinite，也可以显式设置 `SnackbarDuration` 枚举。

HostState 会复制对象中的字段，因此原对象之后被修改或销毁不会影响已经排队的请求。

源码：[`SnackbarVisuals.cpp`](../../src/components/SnackbarVisuals/SnackbarVisuals.cpp)。
