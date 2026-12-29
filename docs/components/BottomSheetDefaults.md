# BottomSheetDefaults 底部面板默认值

[BottomSheet](BottomSheet.md) · [ModalBottomSheet](ModalBottomSheet.md) · [截图](../screenshots/BottomSheet/Standard.png)

`BottomSheetDefaults` 是单例，提供 `hiddenShape`、`expandedShape`、`containerColor`、`elevation`、`scrimColor`、`sheetPeekHeight`（56 dp）、`sheetMaxWidth`（640 dp）、`standardWindowInsets` 和 `modalWindowInsets`。

`BottomSheetDefaults.DragHandle` 的默认视觉尺寸为 32 × 4 dp、胶囊形，组件默认使用主题手柄色和当前 Qt 项目的透明度取舍。手柄是装饰性组件；移除它时应为用户提供可聚焦的展开/关闭操作。

![BottomSheet 手柄与容器](../screenshots/BottomSheet/Standard.png)
