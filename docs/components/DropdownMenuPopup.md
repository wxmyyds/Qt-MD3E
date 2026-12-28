# DropdownMenuPopup

[Menu 用法与交互](Menu.md) · [M3 规格](https://m3.material.io/components/menus/specs) · [QML 源码](../../src/components/DropdownMenuPopup/DropdownMenuPopup.qml) · [示例场景](../../tools/screenshots/Menu/DropdownMenuPopup.qml)

Expressive 分组菜单的弹出层。`anchorPosition` 和 `offset` 决定相对宿主的放置位置；超长内容可滚动。

![Menu · DropdownMenuPopup 的使用场景](../screenshots/Menu/DropdownMenuPopup.png)

**必填** · `bool`：`expanded`

**默认插槽** · `content`

**属性**

- `var`：`onDismissRequest`
- `int`：`anchorPosition`
- `point`：`offset`
- `QtObject`：`properties`
