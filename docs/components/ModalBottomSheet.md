# ModalBottomSheet 模态底部面板

[组件总览](../components.md) · [概览](https://m3.material.io/components/bottom-sheets/overview) · [指南](https://m3.material.io/components/bottom-sheets/guidelines) · [规格](https://m3.material.io/components/bottom-sheets/specs) · [无障碍](https://m3.material.io/components/bottom-sheets/accessibility) · [源码](../../src/components/ModalBottomSheet/ModalBottomSheet.qml)

通过当前窗口的 Overlay 显示次要操作。创建后自动显示，遮罩阻止背景点击，Tab 和 Shift+Tab 在弹层内循环。需要保留背景交互时使用 [BottomSheet](BottomSheet.md)。

```qml
import QtQuick
import MD3E.Components as M

Item {
    width: 420; height: 640
    M.Button { text: "显示选项"; onClicked: loader.active = true }
    Loader {
        id: loader
        active: false
        sourceComponent: M.ModalBottomSheet {
            id: sheet
            onDismissRequest: loader.active = false
            content: Text { text: "可用目的地"; padding: 24; color: sheet.contentColor }
        }
    }
}
```

## 接口与生命周期

- [Compose Material 3](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) 1.5.0 的 `sheetState` 默认是独立的 [SheetState](SheetState.md)，初始 Hidden。组件可用时自动调用 `show()`。宿主用 Loader 管理生命周期，在 `onDismissRequest` 中卸载。程序调用 `sheetState.hide()` 时不发用户关闭通知；如需卸载，待状态到达 Hidden 后再移除，避免打断退出和焦点恢复。
- `sheetMaxWidth` 默认 640 dp；`sheetGesturesEnabled` 默认 true。必填 `content`、可空 `dragHandle`、`contentWindowInsets`、`shape`、`containerColor`、`contentColor` 与[标准款](BottomSheet.md)相同。默认顶角 28 dp，底色 `surfaceContainerLow`，内容色 `onSurface`，排版由内容提供。模态款 `tonalElevation` 默认 0，不绘制投影。
- `scrimColor` 默认 32% 的 `scrim`，使用主题 DefaultEffects（200 ms）改变透明度，弹层随面板隐藏结束而关闭。遮罩颜色不决定是否拦截输入。
- `properties.shouldDismissOnClickOutside` 默认 true。点击遮罩直接请求隐藏，不经过半展开。`properties.shouldDismissOnBackPress` 默认 true，Esc / 返回优先收起一级。请求均受允许状态和 `confirmValueChange` 约束。
- 打开时优先聚焦[手柄](BottomSheetDefaults.md)，没有手柄时定位首个可聚焦内容。收起面板时保持当前焦点项可见。仅持有焦点的弹层关闭时恢复可用的原焦点，避免抢走上层弹窗的焦点。键盘打开时保留焦点环，鼠标打开时不模拟键盘反馈。移除手柄时应提供可聚焦的高度切换及关闭按钮。
- Qt 用 `onDismissRequest` 信号处理器表达 Compose 的必传回调；QML 不强制声明信号处理器，使用 Loader 时请显式接入。Qt 版本覆盖当前窗口，不改变系统窗口状态，不模拟 Android 预测性返回手势。
