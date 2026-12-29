# MenuGroupShapes

[Menu 用法与交互](Menu.md) · [M3 规格](https://m3.material.io/components/menus/specs) · [QML 源码](../../src/components/MenuGroupShapes/MenuGroupShapes.qml) · [示例场景](../../tools/screenshots/Menu/DropdownMenuPopup.qml)

必填 `shape` 和 `inactiveShape`，分别表示初始或悬停轮廓、首次悬停后移出的轮廓。形状可为圆角数值或 `{ topStart, topEnd, bottomStart, bottomEnd }`。建议通过 [MenuDefaults](MenuDefaults.md) 创建。`copy(overrides)` 返回指定属性被替换的新对象。

![Menu · MenuGroupShapes 的使用场景](../screenshots/Menu/DropdownMenuPopup.png)
