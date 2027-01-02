# DropdownMenuPopupPositionProvider

[Menu 用法与交互](Menu.md) · [M3 规格](https://m3.material.io/components/menus/specs) · [C++ 源码](../../src/components/DropdownMenuPopupPositionProvider/DropdownMenuPopupPositionProvider.cpp) · [示例场景](../../tools/screenshots/Menu/DropdownMenuPopup.qml)

[DropdownMenuPopup](DropdownMenuPopup.md) 的定位策略。用 `MenuDefaults.rememberDropdownMenuPopupPositionProvider(dropdownMenuAnchorPosition, offset)` 创建，方向见 [MenuAnchorPosition](MenuAnchorPosition.md)，默认偏移为 `Qt.point(0, 0)`。

- `calculatePosition(anchorBounds, windowSize, layoutDirection, popupContentSize)` 按优先级试算窗口内左上角并返回 `point`。参数分别是 `rect`、`size`、`Qt.LeftToRight` / `Qt.RightToLeft`、`size`。水平偏移在 RTL 下反向，垂直偏移始终向下为正。
- `transformOrigin: point` 只读。定位后按菜单与锚点相交处或最近边确定缩放原点，坐标是 0 至 1 的比例。

优先采用完整容纳菜单的候选坐标。所有候选都超界时约束最后一个候选，空间不足容纳安全边距时居中。

![Menu · DropdownMenuPopupPositionProvider 的使用场景](../screenshots/Menu/DropdownMenuPopup.png)
