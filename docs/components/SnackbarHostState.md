# SnackbarHostState 消息条队列

[组件总览](../components.md) · [概览](https://m3.material.io/components/snackbar/overview) · [指南](https://m3.material.io/components/snackbar/guidelines) · [规格](https://m3.material.io/components/snackbar/specs) · [无障碍](https://m3.material.io/components/snackbar/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/SnackbarHostState) · [源码](../../src/components/SnackbarHostState/SnackbarHostState.qml)

按顺序处理消息，无需手工维护计时器。请将状态对象放在与 [SnackbarHost](SnackbarHost.md) 相同或更长的生命周期内。

```qml
import QtQuick
import MD3E.Components as M

Item {
    id: page
    width: 380; height: 240
    property bool archived: false
    M.SnackbarHostState { id: messages }
    M.Button {
        text: page.archived ? "已归档" : "归档"
        enabled: !page.archived
        onClicked: {
            page.archived = true;
            messages.showSnackbar("邮件已归档", "撤销", true).then(result => {
                if (result === M.SnackbarResult.ActionPerformed) page.archived = false;
            });
        }
    }
    M.SnackbarHost { hostState: messages; width: parent.width; anchors.bottom: parent.bottom }
}
```

- `currentSnackbarData`：只读、可空的 [SnackbarData](SnackbarData.md)。没有当前请求时为 null；调用 `currentSnackbarData?.dismiss()` 可主动关闭当前请求。
- `showSnackbar(message, actionLabel = null, withDismissAction = false, duration)`：正文为字符串，没有操作时传 null，关闭按钮默认不显示。两种调用形式都要求操作标签是非空白的单行文字；空白或换行标签会在入队前抛出 RangeError。省略时长时无操作为 Short，有操作为 Indefinite。
- `showSnackbar(visuals)`：接收 [SnackbarVisuals](SnackbarVisuals.md)。两种形式都在入队时复制消息字段，不受原对象后续修改或销毁影响。
- **Qt 适配**：Compose 1.5.0 的挂起调用映射为 Promise，每次调用独立返回 [SnackbarResult](SnackbarResult.md)。请求完成即更新当前数据，画面等前一条退出后再切换。没有模拟协程取消；不要将销毁宿主视为关闭通知。
