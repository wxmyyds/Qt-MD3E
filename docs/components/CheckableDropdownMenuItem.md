# CheckableDropdownMenuItem

[Menu 用法与交互](Menu.md) · [M3 规格](https://m3.material.io/components/menus/specs) · [QML 源码](../../src/components/CheckableDropdownMenuItem/CheckableDropdownMenuItem.qml) · [示例场景](../../tools/screenshots/Menu/DropdownMenuPopup.qml)

多选项。`checked` 由宿主管理，`onCheckedChange` 接收请求的新值，`checkedLeadingIcon` 可替换选中时的前置图标。

![Menu · CheckableDropdownMenuItem 的使用场景](../screenshots/Menu/DropdownMenuPopup.png)

**必填**

- `Component`：`text`
- `bool`：`checked`
- `var`：`onCheckedChange`

**属性**

- `Component`：`leadingIcon`、`trailingIcon`、`trailingContent`、`supportingText`、`checkedLeadingIcon`
- `var`：`contentPadding`
- `QtObject`：`interactionSource`
- `MenuItemShapes`：`shapes`
- `SelectableMenuItemColors`：`colors`
