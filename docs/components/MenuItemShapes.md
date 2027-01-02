# MenuItemShapes

[Menu 用法与交互](Menu.md) · [M3 规格](https://m3.material.io/components/menus/specs) · [C++ 源码](../../src/components/MenuItemShapes/MenuItemShapes.cpp) · [示例场景](../../tools/screenshots/Menu/DropdownMenuPopup.qml)

必填 `shape` 和 `selectedShape`，分别表示未选中与选中的轮廓。形状可为圆角数值或 `{ topStart, topEnd, bottomStart, bottomEnd }`。建议通过 [MenuDefaults](MenuDefaults.md) 创建。`copy(overrides)` 返回指定属性被替换的新对象。

![Menu · MenuItemShapes 的使用场景](../screenshots/Menu/DropdownMenuPopup.png)
