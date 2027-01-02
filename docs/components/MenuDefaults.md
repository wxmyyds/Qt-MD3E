# MenuDefaults

[Menu 用法与交互](Menu.md) · [M3 规格](https://m3.material.io/components/menus/specs) · [C++ 声明](../../src/components/MenuDefaults/MenuDefaults.h) · [实现](../../src/components/MenuDefaults/MenuDefaults.cpp) · [示例场景](../../tools/screenshots/Menu/DropdownMenuPopup.qml)

[Compose 1.5.0](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) 菜单默认值。Kotlin 常量名在 QML 中以小写字母开头。尺寸单位为 dp，内边距按 `{ start, top, end, bottom }` 提供。

| 默认值 | 含义 |
| --- | --- |
| `defaultMenuProperties` | `focusable`、`dismissOnBackPress`、`dismissOnClickOutside` 均为真 |
| `shape`、`containerColor` | 传统菜单圆角 4、`surfaceContainer` |
| `tonalElevation`、`shadowElevation` | Level 0、Level 2 |
| `groupStandardContainerColor`、`groupVibrantContainerColor` | `surfaceContainerLow`、`tertiaryContainer` |
| `leadingIconSize`、`trailingIconSize` | Expressive 图标 20 |
| `dropdownMenuItemHorizontalArrangement` | 图文间隔 8，尾部内容贴末端；可指定 `spacing` 或分别指定 `leadingSpacing`、`trailingSpacing` |
| `dropdownMenuItemContentPadding`、`dropdownMenuSelectableItemContentPadding` | 传统操作左右各 12；Expressive 操作或选择项四边各 12 |
| `dropdownMenuGroupContentPadding`、`groupSpacing` | 组内上下各 2；组间距 2，由调用方放置 |
| `horizontalDividerPadding` | 左右各 12，上下各 2 |
| `dropdownMenuGroupLabelHorizontalPadding`、`dropdownMenuItemTrailingLabelHorizontalPadding` | 标题起始 12、末端 4；尾标签默认无内距 |

**工厂与插槽**

- `rememberDropdownMenuPopupPositionProvider(dropdownMenuAnchorPosition, offset)` 创建[定位提供器](DropdownMenuPopupPositionProvider.md)。
- `groupShape(index, count)`、`groupShapes(overrides)` 生成 [MenuGroupShapes](MenuGroupShapes.md)。轮廓：`leadingGroupShape`、`middleGroupShape`、`trailingGroupShape`、`standaloneGroupShape`、`inactiveGroupShape`。
- `itemShape(index, count)`、`itemShapes(overrides)` 生成 [MenuItemShapes](MenuItemShapes.md)。轮廓：`leadingItemShape`、`middleItemShape`、`trailingItemShape`、`standaloneItemShape`、`selectedItemShape`。
- `itemColors(overrides)`、`itemVibrantColors(overrides)` 生成 [MenuItemColors](MenuItemColors.md)。`selectableItemColors(overrides)`、`selectableItemVibrantColors(overrides)` 生成 [SelectableMenuItemColors](SelectableMenuItemColors.md)。`overrides` 为可选属性对象。
- 独立类型 `DropdownMenuGroupLabel` 和 `DropdownMenuItemTrailingLabel` 均以默认 `content` 插槽接收文本，支持 `padding`。标题另有 `contentAlignment`，默认垂直居中、起始对齐。

![Menu · MenuDefaults 的使用场景](../screenshots/Menu/DropdownMenuPopup.png)
