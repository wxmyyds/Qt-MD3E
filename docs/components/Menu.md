# Menu 菜单

[组件总览](../components.md) · M3 [Overview](https://m3.material.io/components/menus/overview) · [Guidelines](https://m3.material.io/components/menus/guidelines) · [Specs](https://m3.material.io/components/menus/specs) · [Accessibility](https://m3.material.io/components/menus/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

菜单显示一组临时操作或选项。新界面用 [DropdownMenuPopup](DropdownMenuPopup.md) 与 [DropdownMenuGroup](DropdownMenuGroup.md) 组合 Expressive 垂直菜单。只需一个传统菜单表面时使用 [DropdownMenu](DropdownMenu.md)。两者都以父 `Item` 为锚点，锚点移动时菜单随之定位。宿主通过 `expanded` 控制开合。按 Esc 或点击外部只会触发 `onDismissRequest`；若宿主不更新 `expanded`，菜单会保持打开。点击菜单项后是否关闭也由宿主决定。

## Expressive 菜单

![分组、复选和单选菜单](../screenshots/Menu/DropdownMenuPopup.png)

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

Item {
    id: page
    width: 420; height: 420
    property bool menuOpen: false
    property bool showGrid: true

    M.Button {
        id: trigger
        x: 48; y: 56
        onClick: () => page.menuOpen = true
        Text { text: "视图" }
    }
    M.DropdownMenuPopup {
        parent: trigger
        expanded: page.menuOpen
        onDismissRequest: () => page.menuOpen = false
        popupPositionProvider: M.MenuDefaults.rememberDropdownMenuPopupPositionProvider(M.MenuAnchorPosition.Below)

        M.DropdownMenuGroup {
            shapes: M.MenuDefaults.groupShape(0, 2)
            M.MenuDefaults.DropdownMenuGroupLabel { Text { text: "显示" } }
            M.CheckableDropdownMenuItem {
                shapes: M.MenuDefaults.itemShape(0, 1)
                text: Text { text: "显示网格" }
                supportingText: Text { text: "对齐到单元格" }
                checked: page.showGrid
                checkedLeadingIcon: MaterialSymbol { text: "check" }
                onCheckedChange: value => page.showGrid = value
            }
        }
        Item { implicitHeight: M.MenuDefaults.groupSpacing }
        M.DropdownMenuGroup {
            shapes: M.MenuDefaults.groupShape(1, 2)
            M.DropdownMenuItem {
                shape: M.MenuDefaults.itemShape(0, 1).shape
                text: Text { text: "还原视图" }
                trailingContent: M.MenuDefaults.DropdownMenuItemTrailingLabel { Text { text: "Ctrl+0" } }
                onClick: () => { page.showGrid = true; page.menuOpen = false; }
            }
        }
    }
}
```

- [DropdownMenuItem](DropdownMenuItem.md) 执行一次操作。传 `shape` 使用 Expressive 布局，尾部插槽为 `trailingContent`，可放图标、徽标或快捷键文本。文字标签本身不注册快捷键，需要宿主处理 `Shortcut`。
- [CheckableDropdownMenuItem](CheckableDropdownMenuItem.md) 以 `checked` / `onCheckedChange(value)` 表示多选；[SelectableDropdownMenuItem](SelectableDropdownMenuItem.md) 以 `selected` / `onClick()` 配合共享索引表示单选。两者都需要 `shapes`，默认不生成勾号。需要勾号时分别传 `checkedLeadingIcon`、`selectedLeadingIcon`。
- 首尾组用 `MenuDefaults.groupShape(index, count)`；菜单项按**组内**下标调用 `itemShape(index, count)`。普通操作取返回值的 `.shape`，选择项直接传完整对象。组标题、分隔线都不计入项数。
- 组内可用 [HorizontalDivider](HorizontalDivider.md)，按 `horizontalDividerPadding` 留左右 12、上下 2 dp。不同组用 2 dp 的 `groupSpacing` 显式隔开。长菜单按 M3 Guidelines 用一个连续组，不混用可滚动内容和组间空隙。

## 传统菜单

![传统 DropdownMenu](../screenshots/Menu/DropdownMenu.png)

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

Item {
    id: page
    width: 360; height: 320
    property bool menuOpen: false
    M.Button {
        id: trigger
        x: 40; y: 56
        onClick: () => page.menuOpen = true
        Text { text: "文件" }
    }
    M.DropdownMenu {
        parent: trigger
        expanded: page.menuOpen
        onDismissRequest: () => page.menuOpen = false
        M.DropdownMenuItem {
            text: Text { text: "打开文件" }
            leadingIcon: MaterialSymbol { text: "folder_open" }
            trailingIcon: M.MenuDefaults.DropdownMenuItemTrailingLabel { Text { text: "Ctrl+O" } }
            onClick: () => page.menuOpen = false
        }
        M.DropdownMenuItem {
            text: Text { text: "打印" }
            enabled: false
            onClick: () => page.menuOpen = false
        }
    }
}
```

## 尺寸、配色与动效

- 所有可见项按图标、主辅标签中较宽者、尾部内容、间距和内边距计算自然宽度，弹层再按最大值统一分配。Compose 的 `sizeIn(112.dp, 280.dp)` 作用在内容行上。传统行宽 112–280 dp；Expressive 行外左右各留 4 dp，整体为 120–288 dp。受窗口宽度限制时普通 `Text` 自动换行并撑高所在行；自定义内容须提供可测的自然尺寸。
- 传统菜单为 `surfaceContainer`，圆角 4 dp，上下各 8 dp，行高至少 48 dp。传统行的水平内边距与图文间距均为 12 dp，图标占位至少 24 dp。
- Expressive 组上下各 2 dp，标题至少 32 dp。行表面至少 44 dp，触控高度至少 48 dp，默认内边距四边各 12 dp，图文间距 8 dp，图标占位 20 dp。含辅助文字时另加上下各 2 dp 外距。组外角 16、连接角 8 dp；项首尾外角 12、内角和独立项 4 dp，选中时 12 dp。组首次悬停后移出，圆角收至 8 dp。
- 组和传统容器使用 `MenuDefaults.shadowElevation`（Level 2）绘制投影，`tonalElevation` 默认 0；不为每行重复投影，不压暗窗口。默认无边框，可传 `{ width, color }`。

| 样式 | 组容器 | 一般文字 / 图标 | 选中容器 / 内容 |
| --- | --- | --- | --- |
| 标准 | `surfaceContainerLow` | `onSurface` / `onSurfaceVariant` | `tertiaryContainer` / `onTertiaryContainer` |
| 鲜艳 | `tertiaryContainer` | `onTertiaryContainer` | `tertiary` / `onTertiary` |

用 [MenuDefaults](MenuDefaults.md) 同时设置组和项的配色。禁用优先于选中，内容不透明度为 38%，包括尾部快捷键。悬停、键盘焦点和按下涟漪分别使用 8%、10%、10% 的状态反馈。

开合围绕锚点与弹层的相对位置，从 0.8 到 1 缩放并淡入，退出时反向过渡。缩放、形状和仅在选中时出现的图标宽度使用 `fastSpatial`；透明度、选中容器颜色用 `fastEffects`。同时提供普通与选中图标时原位替换。

## 定位、输入与无障碍

- [MenuAnchorPosition](MenuAnchorPosition.md) 与 [DropdownMenuPopupPositionProvider](DropdownMenuPopupPositionProvider.md) 决定首选位置和翻转顺序。默认 `Below`、零偏移。传统菜单直接使用 `offset`。Expressive 水平安全边距 8 dp，传统菜单 0 dp；上下各预留 48 dp。超高时显示常驻滚动条，可用滚轮、拖动、键盘浏览。
- 允许聚焦时，打开菜单会聚焦视口内第一个完整可见的可用项。传统菜单先恢复 `scrollState.value`；Expressive 弹层每次从顶部开始。滚动时若原焦点项仍完整可见，则保留焦点；若被裁切，则先把焦点移到滚动区域，停稳后再定位可用项。视口内没有完整可见的可用项时，Enter / Space 不触发操作。
- 上下键或 Tab / Shift+Tab 循环移动，Home / End 定位首尾，输入首字母定位下一匹配项。键盘导航会将目标项滚入视口。Enter / Space 激活，Esc 或外部点击按 `properties` 请求关闭。分隔线、间隙和禁用项不参加键盘移动。
- 菜单暴露 `Accessible.PopupMenu`；传统操作、Expressive 操作、多选、单选分别使用 `MenuItem`、`Button`、`CheckBox`、`RadioButton`。文本用于可访问名称，辅助文本与尾部标签用于描述，图标为装饰。自定义内容应设置 `Accessible.name`。
- [Gallery](../../tools/gallery/ExampleMenu.qml) 用真实弹层组合桌面级联：以父菜单项为锚点，优先在 `End` 打开。鼠标悬停、点击或朝子菜单方向按键进入；反向键或 Esc 回到父项，RTL 下左右互换。右键菜单由宿主将锚点放在指针处。此组合不新增独立的子菜单 API。

## 版本依据与差异

以 [Compose Material 3 1.5.0 源码包](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) 的 `Menu.kt`、`MenuDefaults.kt`、`MenuPosition.kt`、[Android 实现](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3-android/1.5.0/material3-android-1.5.0-sources.jar) 及[官方示例](https://github.com/androidx/androidx/blob/81a15b38f0c7/compose/material3/material3/samples/src/main/java/androidx/compose/material3/samples/MenuSamples.kt) 为依据。

- M3 Specs 给出辅助文字 12、图文间距 12、顶部内距 8；按 Compose 默认关闭精确指针尺寸特性的实现，辅助文字用 `bodyMedium`（14），主文字、组标题和尾标签用 `labelLarge`（14），Expressive 图文间距 8、行内上下各 12 dp。
- M3 Accessibility 建议打开时聚焦第一项。Compose 1.5.0 的传统菜单保留 `scrollState`，未规定恢复非零滚动位置时的初始焦点。Qt 在恢复位置后按视口选择第一项，避免激活屏幕外的操作。
- M3 Accessibility 允许禁用项获焦。这里采用 Compose 禁用点击控件的行为，保留可访问的禁用状态，但跳过键盘激活。滚动条和桌面级联按 M3 与官方示例由 Qt Quick 实现；`DropdownMenuPopup` 本身没有 `scrollState` 参数。
- QML 用默认内容插槽、`Component`、回调属性及 `Layout` 代替可组合函数参数和 `Modifier`。`DropdownMenuItem` 用是否显式传入 `shape` 区分两个重载。菜单在 Qt Quick 窗口内显示，不是系统原生菜单。
