# DropdownMenu

[Menu 用法与交互](Menu.md) · [M3 规格](https://m3.material.io/components/menus/specs) · [QML 源码](../../src/components/DropdownMenu/DropdownMenu.qml) · [示例场景](../../tools/screenshots/Menu/DropdownMenu.qml)

锚定父项的菜单容器。`expanded` 由宿主控制，`onDismissRequest` 请求关闭。直接放入菜单项；需要分组时使用 `DropdownMenuPopup`。

![Menu · DropdownMenu 的使用场景](../screenshots/Menu/DropdownMenu.png)

**必填** · `bool`：`expanded`

**默认插槽** · `content`

**属性**

- `var`：`onDismissRequest`
- `point`：`offset`
- `real`：`shape`、`tonalElevation`、`shadowElevation`
- `color`：`containerColor`
- `QtObject`：`properties`
