# SnackbarHost 消息条宿主

[组件总览](../components.md) · [Snackbar](Snackbar.md) · [SnackbarHostState](SnackbarHostState.md) · 官方 [SnackbarHost](https://developer.android.com/reference/kotlin/androidx/compose/material3/SnackbarHost)

`SnackbarHost` 将 `SnackbarHostState` 当前消息呈现在内容上方，不移动其它布局，也不提供 Scaffold。`hostState` 是必填属性；`snackbar` 可选，默认为 `Component { Snackbar {} }`。

![SnackbarHost 场景](../screenshots/Snackbar/Variants.png)

```qml
import QtQuick
import MD3E.Components as M

Item {
    width: 420; height: 240
    M.SnackbarHostState { id: messages }
    M.SnackbarHost {
        width: parent.width
        height: parent.height
        hostState: messages
    }
    Component.onCompleted: messages.showSnackbar("Saved")
}
```

Host 为委托注入 `snackbarData` 和宽度。自定义委托必须接收 `snackbarData`，并在该数据的 `performAction()`/`dismiss()` 上完成请求。当前消息离场后才创建下一条；消息出现时使用礼貌无障碍播报，退出时恢复之前仍可用的焦点。

`SnackbarHost` 的隐式宽度为最大 Snackbar 宽加两侧 margin，默认在底部居中，显示时保留 `Appearance.snackbar.margin`。入场和退出同时使用淡入淡出与 0.8–1 缩放。Esc 只在焦点位于当前消息内时 dismiss；`SnackbarDuration` 由 Host 在实际呈现后计时。

Qt 适配：Compose 的 `snackbar` lambda 以 `Component` 表达，挂起 `showSnackbar` 由 Promise 表达；没有协程取消 API。源码：[`SnackbarHost.cpp`](../../src/components/SnackbarHost/SnackbarHost.cpp)。
