# DropdownMenuItem

[Menu 用法与交互](Menu.md) · [M3 规格](https://m3.material.io/components/menus/specs) · [C++ 源码](../../src/components/DropdownMenuItem/DropdownMenuItem.cpp) · [示例场景](../../tools/screenshots/Menu/DropdownMenuPopup.qml)

动作项要求 `text: Component` 和 `onClick: () => void`，由回调决定是否关闭菜单。

| 用法 | 前后插槽 | 排版与形状 |
| --- | --- | --- |
| 传统，不传 `shape` | `leadingIcon`、`trailingIcon` | `dropdownMenuItemContentPadding`，容器最小高度 48 dp |
| Expressive，传 `shape` | `leadingIcon`、`trailingContent`、`supportingText` | `dropdownMenuSelectableItemContentPadding`，默认 `horizontalArrangement` 来自 MenuDefaults |

`shape` 接收圆角数值或四角对象，例如 `MenuDefaults.itemShape(index, count).shape`。可覆盖 `contentPadding`。`colors: MenuItemColors` 默认 `MenuDefaults.itemColors()`。`enabled` 默认 `true`；可选 `interactionSource` 通过可写 `hovered`、`focused`、`pressed` 观察状态。

![Menu · DropdownMenuItem 的使用场景](../screenshots/Menu/DropdownMenuPopup.png)
