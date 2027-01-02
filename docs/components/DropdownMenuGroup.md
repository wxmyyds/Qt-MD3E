# DropdownMenuGroup

[Menu 用法与交互](Menu.md) · [M3 规格](https://m3.material.io/components/menus/specs) · [C++ 源码](../../src/components/DropdownMenuGroup/DropdownMenuGroup.cpp) · [示例场景](../../tools/screenshots/Menu/DropdownMenuPopup.qml)

一个有独立轮廓和投影的 Expressive 菜单组。默认 `content` 插槽接收标题、分隔线和操作或选择项，组内不自动添加间隔。单组菜单超出可用高度时，背景和投影固定在视口后方，只有组内内容滚动。

- 必填 `shapes: MenuGroupShapes`，通常由 `MenuDefaults.groupShape(index, count)` 生成。首次悬停后移出时过渡到 `inactiveShape`。
- `containerColor` 默认 `groupStandardContainerColor`，鲜艳样式用 `groupVibrantContainerColor` 并配套设置菜单项颜色。
- `tonalElevation`、`shadowElevation` 取 [MenuDefaults](MenuDefaults.md) 的同名值；`border` 默认 `null`，可传 `{ width, color }`。
- `contentPadding` 默认 `MenuDefaults.dropdownMenuGroupContentPadding`，左右 0、上下各 2 dp。
- `interactionSource: QtObject` 可选，提供可写 `hovered` 观察组悬停。

![Menu · DropdownMenuGroup 的使用场景](../screenshots/Menu/DropdownMenuPopup.png)
