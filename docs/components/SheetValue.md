# SheetValue 面板状态枚举

[SheetState](SheetState.md) · [BottomSheet](BottomSheet.md) · [截图](../screenshots/BottomSheet/Standard.png)

`SheetValue` 提供 `Hidden`、`Expanded` 和 `PartiallyExpanded` 三个顶层枚举值，顺序与 Compose Material 3 一致：`Hidden = 0`、`Expanded = 1`、`PartiallyExpanded = 2`。QML 业务通常通过 `SheetState.currentValue` 读取，而不是手动修改内部位置。

![面板状态](../screenshots/BottomSheet/Standard.png)
