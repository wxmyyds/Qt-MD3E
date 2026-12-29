# DropdownMenuPopup

[Menu 用法与交互](Menu.md) · [M3 规格](https://m3.material.io/components/menus/specs) · [QML 源码](../../src/components/DropdownMenuPopup/DropdownMenuPopup.qml) · [示例场景](../../tools/screenshots/Menu/DropdownMenuPopup.qml)

Expressive 弹层以父 `Item` 为锚点，自身不绘制统一背景。把 [DropdownMenuGroup](DropdownMenuGroup.md) 和组间距放入默认 `content` 插槽。

- 必填：`expanded: bool` 和 `onDismissRequest: () => void`。宿主维护开合状态。
- `popupPositionProvider: DropdownMenuPopupPositionProvider`：默认 `MenuDefaults.rememberDropdownMenuPopupPositionProvider(MenuAnchorPosition.Below)`。通过[定位提供器](DropdownMenuPopupPositionProvider.md) 设置方向和偏移。
- `properties`：默认 `MenuDefaults.defaultMenuProperties`，`focusable`、`dismissOnBackPress`、`dismissOnClickOutside` 均为 `true`。

超出可用高度后可滚动，重新打开时从顶部开始。滚动后按[菜单键盘导航规则](Menu.md#定位输入与无障碍)保持焦点项可见。级联菜单由调用方用另一弹层组合，锚定父项，通常选择 `MenuAnchorPosition.End`。

![Menu · DropdownMenuPopup 的使用场景](../screenshots/Menu/DropdownMenuPopup.png)
