# ListItem 列表项

[组件总览](../components.md) · [ListItem 源码](../../src/components/ListItem/ListItem.qml) · [SegmentedListItem](SegmentedListItem.md) · [截图](../screenshots/List/Variants.png)

官方依据：[Lists Overview](https://m3.material.io/components/lists/overview) · [Guidelines](https://m3.material.io/components/lists/guidelines) · [Specs](https://m3.material.io/components/lists/specs) · [Accessibility](https://m3.material.io/components/lists/accessibility)

`ListItem` 是可独立放置的列表项原语，不依赖专用 `List` 容器。使用 Qt `ListView`、`Column` 或 `ColumnLayout` 组织多个条目；分段列表用 `ListItemDefaults.segmentedGap` 设置间距。

![ListItem 与 SegmentedListItem](../screenshots/List/Variants.png)

## 用法

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.ListItem {
    width: 360
    content: Component { Text { text: "账户" } }
    supportingContent: Component { Text { text: "个人资料" } }
    leadingContent: Component { MaterialSymbol { text: "person" } }
    onClick: () => console.log("open account")
}
```

## 接口

| 属性 | 说明 |
| --- | --- |
| `content` | 默认主标题插槽；保留 `headlineContent` 作为显式等价插槽。 |
| `overlineContent` / `supportingContent` | 上方标签和辅助文字插槽。 |
| `leadingContent` / `trailingContent` | 前置和尾部内容插槽。图标、头像、按钮均由调用方组合。 |
| `onClick` | 可空函数。非空时整行是按钮。 |
| `selected`、`checked`、`onCheckedChange` | 通过函数属性表达单选或多选语义；点击不会替调用方写回状态。 |
| `onLongClick` / `onLongClickLabel` | 可选长按回调和无障碍标签。 |
| `colors` / `shapes` / `elevation` / `contentPadding` | 分别为 `ListItemColors`、`ListItemShapes`、`ListItemElevation` 和 `{start, top, end, bottom}`。 |
| `verticalAlignment` / `interactionSource` | 默认自动对齐；交互源可接管状态层反馈。 |

主标题、辅助文字和上方标签由插槽的实际 `Text` 或控件提供；组件会为普通 `Text` 应用 `bodyLarge`、`bodyMedium` 和 `labelSmall`。推荐默认内边距为 16/10/16/10 dp，槽间距 12 dp，图标 20 dp，头像由调用方提供 40 dp 内容。最小高度为一行 56、两行 72、三行 88 dp。

## ListItem 与 SegmentedListItem

`ListItem` 默认 `ListItemDefaults.shapes()`；Expressive 静止形状为 4 dp，悬停 12 dp，按下/聚焦/选中/拖动 16 dp。`SegmentedListItem` 必须传入 `shapes`，通常使用 `ListItemDefaults.segmentedShapes(index, count)`，外侧角 16 dp、内侧角 4 dp。两者都可以独立使用，不要求 `index`、模型或专用父控件。

普通和分段列表项的默认底色都是 `surface`。展开不等于选中。要展示可单独操作的子项，请由父视图插入独立列表项，而不是把子项拼入 `supportingContent`。参见[展开与收起](List.md#展开与收起)。

默认颜色覆盖正常、禁用、选中和拖动四组状态。禁用内容使用 38% `onSurface`，选中使用 `secondaryContainer/onSecondaryContainer`，拖动使用 `tertiaryContainer/onTertiaryContainer`；拖动标高默认为 8 dp。形状动画采用快速空间动效，颜色动画采用效果动效。

形状变化时，普通和分段列表项都按当前动画帧的四角半径绘制。表面将最大角半径同步到 `radius`，供 [Qt 6.8 软件渲染器](https://github.com/qt/qtdeclarative/blob/v6.8.3/src/quick/scenegraph/adaptations/software/qsgsoftwareinternalrectanglenode.cpp#L313)判断圆角外的背景是否需要重绘。

## 输入与无障碍

交互项使用按钮、单选或复选框角色；无交互项是列表项语义。名称优先使用显式 `Accessible.name`，否则从主标题推断。Tab、Space、Enter、长按和焦点状态由整行输入处理，尾部的独立控件仍应自行提供名称与触控目标。Qt 用 `Component` 插槽表达 Compose 的 `@Composable` 内容，用 `contentPadding` 表达 `PaddingValues`。

列表容器应由应用使用 Qt 原生模型和视图组合。
