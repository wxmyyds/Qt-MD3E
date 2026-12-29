# MenuItemColors

[Menu 用法与交互](Menu.md) · [M3 规格](https://m3.material.io/components/menus/specs) · [QML 源码](../../src/components/MenuItemColors/MenuItemColors.qml) · [示例场景](../../tools/screenshots/Menu/DropdownMenuPopup.qml)

操作项颜色。建议通过 `MenuDefaults.itemColors()` 或 `itemVibrantColors()` 创建，可传入以下六种文字和图标颜色的覆盖值。

- 必填 `color`：`textColor`、`leadingIconColor`、`trailingIconColor`、`disabledTextColor`、`disabledLeadingIconColor`、`disabledTrailingIconColor`。
- 容器 `color`：`containerColor`、`disabledContainerColor`，直接构造时默认为透明。
- `copy(overrides)` 按指定属性复制配色。

![Menu · MenuItemColors 的使用场景](../screenshots/Menu/DropdownMenuPopup.png)
