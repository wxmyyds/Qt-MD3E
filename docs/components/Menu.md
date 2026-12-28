# Menu 菜单

[组件总览](../components.md) · 官方 [Overview](https://m3.material.io/components/menus/overview) · [Guidelines](https://m3.material.io/components/menus/guidelines) · [Specs](https://m3.material.io/components/menus/specs) · [Accessibility](https://m3.material.io/components/menus/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

菜单按 Compose Material 3 的公开 API 拆为传统 `DropdownMenu` 和 Expressive 的 `DropdownMenuPopup`/`DropdownMenuGroup`。菜单自身不提供触发按钮；`expanded`、锚点和关闭回调由宿主控制。

![传统 DropdownMenu](../screenshots/Menu/DropdownMenu.png)

## DropdownMenu

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.DropdownMenu {
    id: menu
    expanded: true
    onDismissRequest: () => menu.expanded = false

    M.DropdownMenuItem {
        onClick: () => menu.expanded = false
        text: Component { Text { text: qsTr("Open") } }
        leadingIcon: Component { MaterialSymbol { text: "folder_open" } }
    }
    M.DropdownMenuItem {
        onClick: () => menu.expanded = false
        text: Component { Text { text: qsTr("Save") } }
    }
}
```

`DropdownMenu` 是单一 `surfaceContainer` 表面，默认圆角为 `MenuDefaults.shape`（4dp），宽度限制 112–280dp，内容上下保留 8dp。`shape`、`containerColor`、`tonalElevation`、`shadowElevation`、`offset` 和 `properties` 可按实例覆盖。`properties` 支持 `dismissOnBackPress` 与 `dismissOnClickOutside`，默认均为 `true`。

`DropdownMenuItem` 要求 `text: Component` 和 `onClick`；`leadingIcon`、`trailingIcon`、`trailingContent`、`supportingText` 和 `contentPadding` 可选。传统菜单项高度至少 48dp，`MenuItemColors` 管理文字、前后图标和禁用色。

## Expressive 分组菜单

![分组、复选和单选菜单](../screenshots/Menu/DropdownMenuPopup.png)

```qml
import QtQuick
import MD3E.Components as M

M.DropdownMenuPopup {
    id: popup
    expanded: true
    anchorPosition: M.MenuAnchorPosition.Below

    M.DropdownMenuGroup {
        shapes: M.MenuDefaults.groupShape(0, 1)
        M.CheckableDropdownMenuItem {
            checked: true
            onCheckedChange: value => checked = value
            text: Component { Text { text: qsTr("Keep local copy") } }
        }
        M.SelectableDropdownMenuItem {
            selected: false
            onClick: () => {}
            text: Component { Text { text: qsTr("Compact layout") } }
        }
    }
}
```

`DropdownMenuPopup` 是无单一外框的弹出层，子项必须放进一个或多个 `DropdownMenuGroup`。组可设置 `shapes`、`containerColor`、`contentPadding`、`tonalElevation` 和 `shadowElevation`；用 `MenuDefaults.groupShape(index, count)` 取得首尾连接圆角。

- `DropdownMenuItem` 是动作项，`shape` 可用 `MenuDefaults.itemShape(index, count)`。
- `CheckableDropdownMenuItem` 要求 `checked` 和 `onCheckedChange`，语义角色为 Checkbox；`checkedLeadingIcon` 可替换选中前导图标。
- `SelectableDropdownMenuItem` 要求 `selected` 和 `onClick`，语义角色为 RadioButton；`selectedLeadingIcon` 可替换选中图标。
- `MenuDefaults.DropdownMenuGroupLabel` 和 `DropdownMenuItemTrailingLabel` 是可组合的辅助内容。
- `MenuAnchorPosition` 提供 `Above`、`Below`、`Left`、`Right`、`Start` 和 `End`；RTL 下 Start/End 按镜像解析。

`MenuItemColors` 与 `SelectableMenuItemColors` 分别覆盖动作项和选中项的普通、禁用、选中容器/文字/图标颜色；`MenuItemShapes` 与 `MenuGroupShapes` 保存普通和选中/失焦形状。颜色与形状工厂均由 `MenuDefaults` 提供。

## 交互、尺寸与无障碍

菜单弹层在窗口边缘保留 8dp 水平、48dp 垂直空间，空间不足时翻转到锚点另一侧并限制高度。入场缩放从 0.8 到 1 并淡入，退出反向淡出；组和项目形状使用 FastSpatial，状态层使用悬停 8%、聚焦 10%、按下涟漪 10%。菜单不压暗背景，点击外部按关闭策略退出。

打开后应把焦点移到首个可用项。上下键循环移动，Enter/Return/Space 激活；Expressive 项通过 `Accessible.CheckBox` 或 `Accessible.RadioButton` 暴露选中状态。禁用项可显示但不可激活。组件已提供菜单和菜单项角色；应用仍应为纯图标项提供可见或无障碍名称。菜单不实现搜索、底部菜单或系统原生菜单。

源码：[DropdownMenu](../../src/components/DropdownMenu/DropdownMenu.qml) · [DropdownMenuPopup](../../src/components/DropdownMenuPopup/DropdownMenuPopup.qml) · [DropdownMenuGroup](../../src/components/DropdownMenuGroup/DropdownMenuGroup.qml) · [DropdownMenuItem](../../src/components/DropdownMenuItem/DropdownMenuItem.qml) · [MenuDefaults](../../src/components/MenuDefaults/MenuDefaults.qml)
