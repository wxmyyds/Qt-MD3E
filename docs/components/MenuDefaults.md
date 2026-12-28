# MenuDefaults

[Menu 用法与交互](Menu.md) · [M3 规格](https://m3.material.io/components/menus/specs) · [QML 源码](../../src/components/MenuDefaults/MenuDefaults.qml) · [示例场景](../../tools/screenshots/Menu/DropdownMenuPopup.qml)

标准与鲜明菜单的颜色、内距、形状工厂及标题模板。组和条目的形状工厂接收从零开始的下标以及总数。

![Menu · MenuDefaults 的使用场景](../screenshots/Menu/DropdownMenuPopup.png)

**只读**

- `real`：`tonalElevation`、`shadowElevation`、`shape`
- `color`：`containerColor`、`groupStandardContainerColor`、`groupVibrantContainerColor`
- `var`：`dropdownMenuItemContentPadding`、`dropdownMenuSelectableItemContentPadding`

**工厂与方法** · `itemColors(overrides)`、`itemVibrantColors(overrides)`、`selectableItemColors(overrides)`、`selectableItemVibrantColors(overrides)`、`itemShapes(overrides)`、`itemShape(index, count)`、`groupShapes(overrides)`、`groupShape(index, count)`

**内联类型** · `DropdownMenuGroupLabel`、`DropdownMenuItemTrailingLabel`
