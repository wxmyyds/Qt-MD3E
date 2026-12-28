# DropdownMenuItem

[Menu 用法与交互](Menu.md) · [M3 规格](https://m3.material.io/components/menus/specs) · [QML 源码](../../src/components/DropdownMenuItem/DropdownMenuItem.qml) · [示例场景](../../tools/screenshots/Menu/DropdownMenu.qml)

一次性动作。`text` 提供主标签，`onClick` 执行动作；是否关闭菜单由宿主决定。可组合前置图标、说明和快捷键标签。

![Menu · DropdownMenuItem 的使用场景](../screenshots/Menu/DropdownMenu.png)

**必填**

- `Component`：`text`
- `var`：`onClick`

**属性**

- `Component`：`leadingIcon`、`trailingIcon`、`trailingContent`、`supportingText`
- `var`：`contentPadding`、`shape`
- `QtObject`：`interactionSource`
- `MenuItemColors`：`colors`
