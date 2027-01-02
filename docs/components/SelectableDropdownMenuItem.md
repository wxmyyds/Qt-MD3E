# SelectableDropdownMenuItem

[Menu 用法与交互](Menu.md) · [M3 规格](https://m3.material.io/components/menus/specs) · [C++ 源码](../../src/components/SelectableDropdownMenuItem/SelectableDropdownMenuItem.cpp) · [示例场景](../../tools/screenshots/Menu/DropdownMenuPopup.qml)

单选项，点击回调更新共享选中索引。状态由宿主持有，点击不会自动写回或关闭菜单。

- 必填：`text: Component`、`selected: bool`、`onClick: () => void`、`shapes: MenuItemShapes`。用 `MenuDefaults.itemShape(index, count)` 获取组内轮廓。
- 可选内容：`leadingIcon`、`selectedLeadingIcon`、`supportingText`、`trailingContent`，均为 `Component`。不自动插入勾号。只提供 `selectedLeadingIcon` 时，选中图标横向展开并淡入。
- `colors: SelectableMenuItemColors` 默认 `MenuDefaults.selectableItemColors()`。`horizontalArrangement`、`contentPadding` 默认取 [MenuDefaults](MenuDefaults.md) 的 Expressive 行间距和内距。
- `enabled` 默认 `true`；`interactionSource: QtObject` 可选。无障碍角色为 `Accessible.RadioButton`，同步选中状态。

![Menu · SelectableDropdownMenuItem 的使用场景](../screenshots/Menu/DropdownMenuPopup.png)
