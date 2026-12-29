# 列表容器组合

[组件总览](../components.md) · [ListItem](ListItem.md) · [SegmentedListItem](SegmentedListItem.md) · [截图](../screenshots/List/Variants.png)

Compose Material 3 没有独立的 `List` 组件。请直接使用 Qt Quick 的 `ListView`、`Column`、`ColumnLayout` 或 `Repeater`，将 [ListItem](ListItem.md) / [SegmentedListItem](SegmentedListItem.md) 作为独立委托。

![列表项与分段列表项](../screenshots/List/Variants.png)

## 分段列表

```qml
import QtQuick
import QtQuick.Layouts
import MD3E.Components as M

ColumnLayout {
    width: 360
    spacing: M.ListItemDefaults.segmentedGap
    Repeater {
        model: ["通知", "隐私"]
        delegate: M.SegmentedListItem {
            required property int index
            required property var modelData
            Layout.fillWidth: true
            shapes: M.ListItemDefaults.segmentedShapes(index, 2)
            content: Component { Text { text: modelData } }
        }
    }
}
```

由应用维护模型、选择状态、分隔线和滚动位置；条目不会因脱离某个列表父项而隐藏。需要选择时使用条目的 `selected` 或 `checked` + 回调，状态应保存在模型或宿主对象。

## 展开与收起

在 [Gallery 的阅读列表](../../tools/gallery/ListExample.qml) 中，选择“单操作”并启用“允许展开首项”。点击“阅读计划”可展开两本书。每本书都是一个独立的列表项，书名是标题，章节是辅助文字。点击书目只操作该书，不收起父项。

- **颜色**：[M3 Lists Specs](https://m3.material.io/components/lists/specs) 的 List – Expand 令牌和 Compose Material 3 1.5.0 的 `ExpandedListTokens` 都将普通、分段列表的展开项底色指定为 `surface`。圆形箭头底色从 `surface` 变为 `surfaceContainer`，图标始终为 `onSurface`。父子项分别响应悬停、按下和聚焦；展开不会触发选中配色。
- **布局与动效**：父项与书目组成一组，外角 16 dp。普通列表连续排列；分段列表内角 4 dp，间隔 2 dp。按 [Guidelines](https://m3.material.io/components/lists/guidelines) 的父子关系，将书目排成底部对齐的一列，通过同一个视口[垂直展开、收起](https://developer.android.com/reference/kotlin/androidx/compose/animation/package-summary)。文字、图标和书目间距保持不变。视口高度按 `Appearance.fastSpatial` 的弹簧参数（刚度 800、阻尼比 0.6）逐帧计算，展开时允许越过目标高度后回弹，中途反向保留当前速度。
- **键盘与无障碍**：按 [Accessibility](https://m3.material.io/components/lists/accessibility) 使用上下键移动，Space 或 Enter 激活当前项。收起时书目退出键盘导航，动画结束后移除。父项通过 `Accessible.description` 提供辅助文字和“已展开／已收起”状态。

[Compose 官方展开示例](https://github.com/androidx/androidx/blob/81a15b38f0c7/compose/material3/material3/samples/src/main/java/androidx/compose/material3/samples/ListSamples.kt#L454-L508) 由调用方维护展开状态，显式为父子项统一指定 `surfaceContainer`，并以复选框演示子项选择。这是示例配置，不是默认配色。Gallery 使用设计令牌的默认配色和单操作书目；列表项本身没有 `expanded` 参数。

## Qt 适配

Compose 的 `LazyColumn`、`Arrangement.spacedBy` 和作用域委托在 QML 中分别映射为 Qt 视图/布局、`spacing` 和 `Component`。
