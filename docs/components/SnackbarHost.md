# SnackbarHost 消息条宿主

[组件总览](../components.md) · [概览](https://m3.material.io/components/snackbar/overview) · [指南](https://m3.material.io/components/snackbar/guidelines) · [规格](https://m3.material.io/components/snackbar/specs) · [无障碍](https://m3.material.io/components/snackbar/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [源码](../../src/components/SnackbarHost/SnackbarHost.qml)

将宿主放在内容上方、导航和悬浮按钮上方的可用区域，不要遮挡常用操作。它不提供 Scaffold，也不会移动其他组件。

```qml
import QtQuick
import MD3E.Components as M

Item {
    width: 420; height: 240
    M.SnackbarHostState { id: messages }
    M.Button {
        text: "保存"
        onClicked: {
            text = "已保存";
            messages.showSnackbar("更改已保存");
        }
    }
    M.SnackbarHost {
        hostState: messages
        width: parent.width
        anchors.bottom: parent.bottom
        snackbar: M.Snackbar { actionOnNewLine: true }
    }
}
```

- `hostState` 必填，类型为 [SnackbarHostState](SnackbarHostState.md)。一个队列请只接一个显示宿主。
- `snackbar` 是 Component，默认 [Snackbar](Snackbar.md)。宿主在当前回调结束后创建委托，注入 `snackbarData` 和宽度；自定义委托需接收这两个属性并提供高度。
- 空闲时隐式高度为 0。显示时上下和左右各预留 12 dp，表面居中且不超过 600 dp。FastEffects 150 ms 淡入淡出，FastSpatial 350 ms 在 0.8 和 1 间缩放。退出时停止接受操作，退出结束后才显示下一条。定时器在实际呈现时启动，隐藏宿主后重新显示会重新计时。
- 出现时通过 Qt 6.8 的 `Accessible.announce` 发出礼貌播报，不主动移焦。Tab / Shift+Tab 可自由进出，Enter / 空格激活按钮，只有焦点在消息条内时 Esc 才关闭。关闭时若焦点仍在内部，恢复到可见且启用的先前控件。实际播报由平台和辅助软件决定。
- 自动消失的信息应在触发操作附近同时提供行内反馈；有操作时推荐常驻并提供关闭按钮。
