# SnackbarHostState 消息条队列

[组件总览](../components.md) · [Snackbar](Snackbar.md) · [SnackbarHost](SnackbarHost.md) · [SnackbarData](SnackbarData.md) · 官方 [SnackbarHostState](https://developer.android.com/reference/kotlin/androidx/compose/material3/SnackbarHostState)

![消息条与操作示例](../screenshots/Snackbar/Variants.png)

`SnackbarHostState` 保存当前消息并按调用顺序排队。把它放在与 `SnackbarHost` 相同或更长的生命周期内。

```qml
import QtQuick
import MD3E.Components as M

Item {
    width: 440; height: 120
    M.SnackbarHostState { id: messages }
    M.SnackbarHost { anchors.fill: parent; hostState: messages }

    Component.onCompleted: {
        messages.showSnackbar("Archived", "Undo", true).then(result => {
            if (result === M.SnackbarResult.ActionPerformed)
                console.log("undo");
        });
    }
}
```

## API

- `currentSnackbarData`：只读、可空的 `SnackbarData`。调用其 `dismiss()` 可结束当前消息。
- `showSnackbar(message, actionLabel = null, withDismissAction = false, duration = undefined)`：复制输入文字并返回 Promise。省略时长时，无操作使用 `Short`，有操作使用 `Indefinite`。
- `showSnackbar(visuals)`：接收 `SnackbarVisuals` 对象，同样复制消息字段再入队。

消息正文必须为字符串；操作标签必须是非空、单行字符串，否则在入队前抛出 `TypeError` 或 `RangeError`。每个 Promise 只完成一次，结果见 [SnackbarResult](SnackbarResult.md)。Qt 端把 Compose 的挂起函数映射为 Promise，这是接口适配而不是额外的异步线程。

源码：[`SnackbarHostState.cpp`](../../src/components/SnackbarHostState/SnackbarHostState.cpp)。
