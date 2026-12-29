# FloatingToolbarColors 工具栏配色

[概览](https://m3.material.io/components/toolbars/overview) · [规格与令牌](https://m3.material.io/components/toolbars/specs) · [指南](https://m3.material.io/components/toolbars/guidelines) · [无障碍](https://m3.material.io/components/toolbars/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/FloatingToolbarColors) · [源码](../../src/components/FloatingToolbarColors/FloatingToolbarColors.qml) · [组件总览](../components.md)

![横向悬浮工具栏：每个主题内左列展开、右列收起。前两行为标准和鲜明栏，后两行带配套 FAB](../screenshots/Toolbars/Horizontal.png)

对应 Compose Material 3 1.5.0 的四个颜色字段。使用声明式属性绑定或工厂获得随主题更新的颜色，不修改全库 46 个颜色角色。

| 属性 | 标准 | 鲜明 |
| --- | --- | --- |
| toolbarContainerColor | surfaceContainer | primaryContainer |
| toolbarContentColor | onSurface | onPrimaryContainer |
| fabContainerColor | primaryContainer | tertiaryContainer |
| fabContentColor | onPrimaryContainer | onTertiaryContainer |

标准 / 鲜明工厂分别为 FloatingToolbarDefaults.standardFloatingToolbarColors(overrides = {})、vibrantFloatingToolbarColors(overrides = {})；组件直接使用 FloatingToolbarColors {} 时默认标准色。配套 FAB 按其自身标准 / 鲜明变体取默认值。若要使用自定义配色对象中的 FAB 色，将按钮的 containerColor、contentColor 显式绑定到该对象的 fabContainerColor、fabContentColor。

copy(overrides = {}) 复制调用时四个字段及配色风格，不修改原对象，返回独立 FloatingToolbarColors。复制的字段为当前值；若要实时跟随主题，使用原对象绑定或工厂。

默认 `IconButton` 使用工具栏内容色。默认的 `IconToggleButton` 与 `FilledTonalIconToggleButton` 未选中时为透明底，选中时标准用 `secondaryContainer / onSecondaryContainer`，鲜明用 `surfaceContainer / onSurface`。后两种按钮若用工厂显式覆盖配色，则按按钮自己的完整配色处理。按下是否变形取决于按钮的 `shapes`。禁用反馈交给子组件，不给整栏降低透明度。

标准内容与配套 FAB 采用 Compose 1.5.0 源码中的实际默认值，详见 [FloatingToolbarDefaults](FloatingToolbarDefaults.md) 的取舍说明。颜色映射集中在 `Appearance.toolbar`。

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.HorizontalFloatingToolbar {
    id: bar
    property bool favorite: true
    expanded: true
    colors: M.FloatingToolbarDefaults.vibrantFloatingToolbarColors()
    M.FilledTonalIconToggleButton {
        Accessible.name: "收藏"
        checked: bar.favorite
        onCheckedChange: value => bar.favorite = value
        MaterialSymbol { text: "favorite" }
    }
}
```
