# BottomSheet 标准底部面板

[组件总览](../components.md) · [C++ 声明](../../src/components/BottomSheet/BottomSheet.h) · [共享实现](../../src/components/BottomSheet/SheetPanel.cpp) · [BottomSheetDefaults](BottomSheetDefaults.md) · [SheetState](SheetState.md) · [截图](../screenshots/BottomSheet/Standard.png)

官方依据：[Bottom sheets Overview](https://m3.material.io/components/bottom-sheets/overview) · [Guidelines](https://m3.material.io/components/bottom-sheets/guidelines) · [Specs](https://m3.material.io/components/bottom-sheets/specs) · [Accessibility](https://m3.material.io/components/bottom-sheets/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

`BottomSheet` 是嵌入宿主布局的非模态底部面板，不绘制遮罩，背景仍可操作。它对齐 Compose 1.5/1.6 的独立 BottomSheet API。

![标准 BottomSheet](../screenshots/BottomSheet/Standard.png)

```qml
import QtQuick
import MD3E.Components as M

Item {
    width: 420; height: 520
    M.BottomSheet {
        anchors.fill: parent
        sheetState: M.SheetState { id: sheet }
        content: Component {
            Column { padding: 24; Text { text: "Related actions" } }
        }
    }
    Component.onCompleted: sheet.show()
}
```

## 接口

`sheetState` 类型为 [SheetState](SheetState.md)，默认隐藏；`maxWidth` 默认 640 dp；`gesturesEnabled` 和 `backHandlerEnabled` 默认 true；`content` 必填 `Component`。`dragHandle` 默认 `BottomSheetDragHandle`，可传 `null`。`shape` 默认顶角 28 dp、底角 0；`containerColor` 为 `surfaceContainerLow`；`tonalElevation` 默认 1；`shadowElevation` 默认 0。`onDismissRequest` 仅在用户关闭并到达 Hidden 时触发。

调用 `show()`、`expand()`、`partialExpand()`、`hide()` 控制状态；允许的状态、确认回调和动画由 `SheetState` 负责。内容应使用自然高度，并避免嵌套同方向滚动视图。Qt 用 `Component` 表达 Compose 的内容 lambda，用 `sheetState` 代替 `state`，因为 `QQuickItem` 已有 `state: string` 状态机属性。
