# BottomSheetDefaults 底部面板默认手柄

[组件总览](../components.md) · [概览](https://m3.material.io/components/bottom-sheets/overview) · [指南](https://m3.material.io/components/bottom-sheets/guidelines) · [规格](https://m3.material.io/components/bottom-sheets/specs) · [无障碍](https://m3.material.io/components/bottom-sheets/accessibility) · [源码](../../src/components/BottomSheetDefaults/BottomSheetDefaults.qml)

通过 `M.BottomSheetDefaults.DragHandle {}` 提供 [BottomSheet](BottomSheet.md) 和 [ModalBottomSheet](ModalBottomSheet.md) 默认的 `dragHandle` 模板。对照 [Compose Material 3 1.5.0 的 BottomSheetDefaults](https://developer.android.com/reference/kotlin/androidx/compose/material3/BottomSheetDefaults) 中的 DragHandle，支持 `width`、`height`、`shape`、`color` 覆盖；默认样式集中在 [Appearance.bottomSheet](../../src/theme/Appearance.qml)。

- 标记为水平居中的 32 × 4 dp 胶囊，`shape` 默认为高度一半。Compose 源码的默认颜色引用 `onSurfaceVariant`；本库按官网手柄不透明度令牌取该色的 40%。无文字、独立阴影或固定排版。
- 面板在标记上下各保留至少 16 dp，顶部交互区域至少 48 dp 高。悬停、按下、拖动和键盘聚焦复用状态层。键盘焦点环使用 `secondary`，间隔 2 dp、线宽 3 dp。禁用后不接受交互。
- 面板为手柄提供单一带名称的按钮语义，装饰标记本身不重复播报。Tab 定位，单击、空格、Enter 或无障碍按下操作从半展开切换到展开，再请求关闭。若不允许隐藏则回到半展开。切换遵循 [SheetState](SheetState.md) 的动效和确认规则。
- 自定义模板只提供标记，不需要另建点击区域。设为 null 时移除整个手柄区，宿主负责提供无需拖动的替代操作。
