# SelectableMenuItemColors

[Menu 用法与交互](Menu.md) · [M3 规格](https://m3.material.io/components/menus/specs) · [C++ 源码](../../src/components/SelectableMenuItemColors/SelectableMenuItemColors.cpp) · [示例场景](../../tools/screenshots/Menu/DropdownMenuPopup.qml)

标准和鲜艳菜单的单选、多选配色。建议用 `MenuDefaults.selectableItemColors()` 或 `selectableItemVibrantColors()` 构造，`copy(overrides)` 按指定属性复制配色。直接构造时以下 `color` 属性均为必填。

- 普通：`containerColor`、`textColor`、`leadingIconColor`、`trailingContentColor`。
- 禁用：`disabledContainerColor`、`disabledTextColor`、`disabledLeadingIconColor`、`disabledTrailingContentColor`。
- 已选：`selectedContainerColor`、`selectedTextColor`、`selectedLeadingIconColor`、`selectedTrailingContentColor`。

禁用配色优先于已选配色。

![Menu · SelectableMenuItemColors 的使用场景](../screenshots/Menu/DropdownMenuPopup.png)
