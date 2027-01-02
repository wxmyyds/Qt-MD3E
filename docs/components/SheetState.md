# SheetState 面板状态

[C++ 声明](../../src/components/SheetState/SheetState.h) · [实现](../../src/components/SheetState/SheetState.cpp) · [Compose Material 3 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar)

[BottomSheet](BottomSheet.md) · [ModalBottomSheet](ModalBottomSheet.md) · [SideSheet](SideSheet.md) · [SheetValue](SheetValue.md) · [截图](../screenshots/BottomSheet/Standard.png)

`SheetState` 是 BottomSheet、ModalBottomSheet、SideSheet 和 ModalSideSheet 共用的非可视状态对象。它与 Compose Material 3 的 `SheetState` 对齐，QML 中将宿主 `Item.state` 冲突的参数名统一写为 `sheetState`。

![面板展开状态](../screenshots/BottomSheet/Standard.png)

## 属性与方法

| 成员 | 说明 |
| --- | --- |
| `initialValue` | 初始 `SheetValue`，默认 Hidden。 |
| `enabledValues` | 可用状态数组，默认 Hidden、PartiallyExpanded、Expanded；SideSheet 只允许 Hidden、Expanded。 |
| `confirmValueChange` | `value => bool`，返回 false 拒绝状态请求。 |
| `currentValue` / `targetValue` | 当前锚点与动画目标，只读。 |
| `isVisible` / `isAnimationRunning` | 可见性和动画状态，只读。 |
| `hasExpandedState` / `hasPartiallyExpandedState` | 当前宿主是否有对应锚点。 |
| `requireOffset()` | 返回当前面板相对宿主的偏移；尚未布局时抛错。 |
| `show()` / `expand()` / `partialExpand()` / `hide()` | 请求显示、展开、半展开或隐藏。 |

`show()` 在支持半展开时先进入 PartiallyExpanded，否则直接 Expanded。`confirmValueChange` 适用于程序和用户请求；未启用的程序状态会报告错误，用户拖动请求会被忽略。拖拽、返回键和遮罩关闭由宿主组件决定是否允许。

### Qt 适配

Compose 的动画规格、`WindowInsets` 和 `Modifier` 在 Qt 中分别用主题动效、`Qt.rect` 和布局属性表达。`SheetState` 不创建视觉项，也不负责无障碍焦点；面板关闭后是否卸载由宿主 Loader 处理。项目使用 `SheetValue.Hidden/Expanded/PartiallyExpanded` 的顶层枚举。
