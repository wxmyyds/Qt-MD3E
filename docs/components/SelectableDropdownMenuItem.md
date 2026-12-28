# SelectableDropdownMenuItem

[Menu 用法与交互](Menu.md) · [M3 规格](https://m3.material.io/components/menus/specs) · [QML 源码](../../src/components/SelectableDropdownMenuItem/SelectableDropdownMenuItem.qml) · [示例场景](../../tools/screenshots/Menu/DropdownMenuPopup.qml)

单选项。通过 `selected` 和 `onClick` 与共享的选中索引配合；`selectedLeadingIcon` 表示选中内容。

![Menu · SelectableDropdownMenuItem 的使用场景](../screenshots/Menu/DropdownMenuPopup.png)

**必填**

- `Component`：`text`
- `bool`：`selected`
- `var`：`onClick`

**属性**

- `Component`：`leadingIcon`、`trailingIcon`、`trailingContent`、`supportingText`、`selectedLeadingIcon`
- `var`：`contentPadding`
- `QtObject`：`interactionSource`
- `MenuItemShapes`：`shapes`
- `SelectableMenuItemColors`：`colors`
