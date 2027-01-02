# DropdownMenu

[Menu 用法与交互](Menu.md) · [M3 规格](https://m3.material.io/components/menus/specs) · [C++ 源码](../../src/components/DropdownMenu/DropdownMenu.cpp) · [示例场景](../../tools/screenshots/Menu/DropdownMenu.qml)

传统菜单，父 `Item` 是定位锚点。默认内容插槽直接接收菜单项、分隔线或 `Repeater`。触发控件放在菜单外。

- 必填：`expanded: bool`、`onDismissRequest: () => void`。点选菜单项后是否关闭由宿主决定。
- `offset: point`：默认 `Qt.point(0, 0)`，在 RTL 下水平偏移反向。
- `scrollState: QtObject`：可读写 `value`，默认对象提供只读 `maxValue`、`isScrollInProgress`。超高内容在弹窗内滚动。重新打开时先恢复滚动位置，允许聚焦时再聚焦首个完整可见的可用项。
- `properties`：默认 `MenuDefaults.defaultMenuProperties`，控制 `focusable`、`dismissOnBackPress`、`dismissOnClickOutside`。
- `shape`、`containerColor`、`tonalElevation`、`shadowElevation` 默认取 [MenuDefaults](MenuDefaults.md) 的同名值。`border` 默认为 `null`，可传 `{ width, color }`。

需要分组时使用 [DropdownMenuPopup](DropdownMenuPopup.md)。

![Menu · DropdownMenu 的使用场景](../screenshots/Menu/DropdownMenu.png)
