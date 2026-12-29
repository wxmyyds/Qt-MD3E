# ModalBottomSheet 模态底部面板

[BottomSheet](BottomSheet.md) · [ModalBottomSheetDefaults](ModalBottomSheetDefaults.md) · [ModalBottomSheetProperties](ModalBottomSheetProperties.md) · [截图](../screenshots/BottomSheet/Modal.png)

`ModalBottomSheet` 在当前窗口 Overlay 中显示面板并阻止背景交互。它与 [BottomSheet](BottomSheet.md) 共享内容、形状、状态和手柄接口。

![模态 BottomSheet](../screenshots/BottomSheet/Modal.png)

```qml
import QtQuick
import MD3E.Components as M

Item {
    width: 420; height: 520
    M.ModalBottomSheet {
        sheetState: M.SheetState { id: sheet }
        properties: M.ModalBottomSheetProperties {}
        content: Component { Text { text: "Filter results"; padding: 24 } }
    }
    Component.onCompleted: sheet.show()
}
```

`sheetMaxWidth` 默认 640 dp，`sheetGesturesEnabled` 默认 true，`scrimColor` 默认 32% `scrim`。`properties.shouldDismissOnBackPress` 与 `shouldDismissOnClickOutside` 默认 true；它们只控制关闭请求，不取消遮罩的输入拦截。`onDismissRequest` 适合卸载 Loader，程序调用 `hide()` 不会当作用户关闭回调。

Qt 适配：Compose 的必传 `onDismissRequest` 是 QML 信号处理器；Compose 的 `state` 参数在 Qt 中统一命名为 `sheetState`，以避免与 `Item.state` 冲突。
