# ButtonGroup 按钮组

[组件总览](../components.md) · [概览](https://m3.material.io/components/button-groups/overview) · [指南](https://m3.material.io/components/button-groups/guidelines) · [规格与令牌](https://m3.material.io/components/button-groups/specs) · [无障碍](https://m3.material.io/components/button-groups/accessibility) · [Compose Material 3 1.5.0](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [AndroidX 源码](https://github.com/androidx/androidx/blob/81a15b38f0c7/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/ButtonGroup.kt)

将相关操作放在一行。组只负责布局、按压扩展和溢出菜单；互斥、多选及是否允许取消选择由宿主控制。

![标准组、连接组和空间不足时的溢出入口](../screenshots/ButtonGroup/Layouts.png)

```qml
import QtQuick
import MD3E.Components as M

M.ButtonGroup {
    id: group
    property int period: 0
    horizontalArrangement: M.ButtonGroupDefaults.connectedSpaceBetweenArrangement
    M.ButtonGroup.ToggleableItem {
        label: qsTr("Day")
        checked: group.period === 0
        onCheckedChange: () => group.period = 0
        shapes: M.ButtonGroupDefaults.connectedLeadingButtonShapes()
    }
    M.ButtonGroup.ToggleableItem {
        label: qsTr("Week")
        checked: group.period === 1
        onCheckedChange: () => group.period = 1
        shapes: M.ButtonGroupDefaults.connectedTrailingButtonShapes()
    }
}
```

## 插槽、布局与输入

默认 `content` 接收[按钮](Button.md)、[图标按钮](IconButton.md)及组内声明。`ButtonGroup.ClickableItem` 要求 `label: string` 和 `onClick`，可选 `icon: Component`；`ButtonGroup.ToggleableItem` 要求 `label`、`checked` 与 `onCheckedChange`，其余参数见 [ToggleButton](ToggleButton.md)。两种声明分别使用 tonal 操作按钮和 tonal 切换按钮。可设置正的 `weight`，其他子项用 `Layout.horizontalStretchFactor`。

- `horizontalArrangement` 默认 `ButtonGroupDefaults.horizontalArrangement`。标准间隔 XS/S/M/L/XL 分别为 18/12/8/8/8 dp；`spacingFor(buttonSize)` 取对应值。`verticalAlignment` 默认 `Qt.AlignTop`，也支持垂直居中和底对齐。RTL 镜像顺序。
- 连接组用 2 dp 间距，分别传 `connectedLeadingButtonShapes()`、`connectedMiddleButtonShapes()`、`connectedTrailingButtonShapes()`。S 档内角 8 dp、按下 4 dp，外侧和选中为全圆角。按下借用相邻项宽度，`expandedRatio` 默认 0.15；FastSpatial 过渡后回到自然宽度。组内按钮不绘制单独阴影。
- `overflowIndicator: Component` 默认 `ButtonGroupDefaults.OverflowIndicator`，设为 `null` 关闭自动折叠。空间不足时尾部按钮移入菜单。`menuState: ButtonGroupMenuState` 通过 `show()`、`dismiss()` 和 `isExpanded` 管理菜单，默认收起。
- Tab 在可用操作之间移动，Space / Enter 激活，Esc 关闭菜单。各项保留自己的禁用状态。溢出项使用源按钮的 `Accessible.name`；纯图标按钮要显式提供名称，不能只提供图标。

[ButtonGroupDefaults](ButtonGroupDefaults.md) · [ButtonGroupMenuState](ButtonGroupMenuState.md) · [完整场景](../../tools/screenshots/ButtonGroup/Layouts.qml)
