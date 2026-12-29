# MenuAnchorPosition

[Menu 用法与交互](Menu.md) · [M3 规格](https://m3.material.io/components/menus/specs) · [QML 源码](../../src/components/MenuAnchorPosition/MenuAnchorPosition.qml) · [示例场景](../../tools/screenshots/Menu/DropdownMenuPopup.qml)

[定位提供器](DropdownMenuPopupPositionProvider.md) 的首选放置策略。

- `Above`、`Below`：优先在上方或下方，先对齐起始边；空间不足时尝试另一侧。
- `Left`、`Right`：物理左、右。`Start`、`End`：相对布局方向，RTL 时镜像。侧向弹出优先对齐锚点上边，再尝试下边。
- `MenuAnchorPosition.Custom`：声明内联对象，提供 `xCandidates: scope => [...]` 和 `yCandidates: scope => [...]`。各函数按优先级返回窗口内左上角的候选坐标列表。Compose 的 `MenuPositionScope` 映射为含 `anchorBounds`、`windowSize`、`menuSize` 和 `layoutDirection` 的参数对象。

![Menu · MenuAnchorPosition 的使用场景](../screenshots/Menu/DropdownMenuPopup.png)
