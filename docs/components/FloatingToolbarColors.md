# FloatingToolbarColors 工具栏配色

[概览](https://m3.material.io/components/toolbars/overview) · [规格与令牌](https://m3.material.io/components/toolbars/specs) · [指南](https://m3.material.io/components/toolbars/guidelines) · [无障碍](https://m3.material.io/components/toolbars/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/FloatingToolbarColors) · [源码](../../src/components/FloatingToolbarColors/FloatingToolbarColors.qml) · [组件总览](../components.md)

对应 Compose Material 3 1.5.0 的四个颜色字段。使用声明式属性绑定或工厂获得随主题更新的颜色，不修改全库 46 个颜色角色。

| 属性 | 标准 | 鲜明 |
| --- | --- | --- |
| toolbarContainerColor | surfaceContainer | primaryContainer |
| toolbarContentColor | onSurfaceVariant | onPrimaryContainer |
| fabContainerColor | secondaryContainer | tertiaryContainer |
| fabContentColor | onSecondaryContainer | onTertiaryContainer |

标准 / 鲜明工厂分别为 FloatingToolbarDefaults.standardFloatingToolbarColors(overrides = {})、vibrantFloatingToolbarColors(overrides = {})；组件直接使用 FloatingToolbarColors {} 时默认标准色。配套 FAB 按其自身标准 / 鲜明变体取默认值。若要使用自定义配色对象中的 FAB 色，将按钮的 containerColor、contentColor 显式绑定到该对象的 fabContainerColor、fabContentColor。

copy(overrides = {}) 复制调用时四个字段及配色风格，不修改原对象，返回独立 FloatingToolbarColors。复制的字段为当前值；若要实时跟随主题，使用原对象绑定或工厂。

子项 standard / tonal IconButton 默认透明底，选中时标准用 secondaryContainer / onSecondaryContainer，鲜明用 surfaceContainer / onSurface；在悬浮栏内保持圆形，按下仍有形变。填充按钮保留自己的强调色。disabled 由子组件按 onSurface 38% 处理，不给整栏降低透明度。显式子项颜色覆盖保留。

工具栏专用令牌优先于 Compose 1.5.0 实现中的 TODO 默认：标准内容 onSurfaceVariant 而非 onSurface，标准配套 FAB secondaryContainer 而非 primaryContainer。颜色映射集中在 Appearance.toolbar。

```qml
import QtQuick
import MD3E.Components as M

M.HorizontalFloatingToolbar {
    expanded: true
    colors: M.FloatingToolbarDefaults.vibrantFloatingToolbarColors()
    M.IconButton { text: "收藏"; iconName: "favorite"; variant: "tonal"; checkable: true }
}
```
