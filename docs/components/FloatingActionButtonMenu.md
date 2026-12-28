# FloatingActionButtonMenu 悬浮操作菜单

[组件总览](../components.md) · [概览](https://m3.material.io/components/fab-menu/overview) · [指南](https://m3.material.io/components/fab-menu/guidelines) · [规格与令牌](https://m3.material.io/components/fab-menu/specs) · [无障碍](https://m3.material.io/components/fab-menu/accessibility) · [Compose Material 3 1.5.0](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [AndroidX 源码](https://github.com/androidx/androidx/blob/81a15b38f0c7/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/FloatingActionButtonMenu.kt)

把一组相关动作放在同一个悬浮入口上方。菜单是布局容器，不会自动弹出模态遮罩；宿主负责展开状态、选中动作及返回策略。

![菜单的收起入口和展开状态](../screenshots/FloatingActionButtonMenu/Variants.png)

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.FloatingActionButtonMenu {
    id: menu
    expanded: false
    button: M.ToggleFloatingActionButton {
        checked: menu.expanded
        onCheckedChange: next => menu.expanded = next
        Accessible.name: checked ? qsTr("Close") : qsTr("Create")
        MaterialSymbol { text: menu.expanded ? "close" : "add" }
    }
    M.FloatingActionButtonMenuItem {
        icon: MaterialSymbol { text: "upload" }
        text: Text { text: qsTr("Upload") }
        onClick: () => menu.expanded = false
    }
    M.FloatingActionButtonMenuItem {
        text: Text { text: qsTr("New folder") }
        onClick: () => menu.expanded = false
    }
}
```

## 类型和交互

- `FloatingActionButtonMenu` 要求 `expanded: bool` 和 `button: Component`。默认 `content` 放置菜单项。`horizontalAlignment` 默认 `Qt.AlignRight`，也支持 `Qt.AlignLeft` 和 `Qt.AlignHCenter`。RTL 镜像起止位置。边距 16 dp，入口与菜单间距 8 dp，项间 4 dp。限制高度后列表可纵向滚动，入口固定在下方。
- `ToggleFloatingActionButton` 要求 `checked` 和 `onCheckedChange`。`contentAlignment` 默认靠下、靠末端。`containerColor`、`iconColor`、`containerSize`、`containerCornerRadius`、`iconSize` 接受按选中进度求值的函数。默认从 56 dp、16 dp 圆角的 primaryContainer 过渡至直径 56 dp 的 primary 圆，图标从 24 缩至 20 dp。中、大入口请成套使用 [ToggleFloatingActionButtonDefaults](ToggleFloatingActionButtonDefaults.md) 中对应的尺寸和圆角工厂。
- `FloatingActionButtonMenuItem` 必填 `onClick` 和 `text: Component`，可选 `icon: Component`、`containerColor` 和 `contentColor`。默认 primaryContainer / onPrimaryContainer，全圆角，高 56 dp，水平内距 24 dp；图标 24 dp，间距 8 dp，文字 titleMedium。操作项没有独立投影。

入口与菜单项可设置 `interactionSource`；由下向上错峰展开，宽度和透明度分别使用空间与效果动效。未显示的项不接受点击。Tab 到可用按钮，Space / Enter 激活。入口要提供 `Accessible.name`，菜单项使用文字作为名称并暴露菜单项角色。键盘退出和点击外部收起由宿主按页面需要处理。

[场景源码](../../tools/screenshots/FloatingActionButtonMenu/Variants.qml) · [Gallery 示例](../../tools/gallery/FabMenuExample.qml)
