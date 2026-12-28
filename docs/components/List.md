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

## Qt 适配

Compose 的 `LazyColumn`、`Arrangement.spacedBy` 和作用域委托在 QML 中分别映射为 Qt 视图/布局、`spacing` 和 `Component`。本页保留以解释旧 `List` 文档链接；不存在 `M.List`、`variant`、`selectionMode`、`selectedIndexes`、`expandedIndexes` 或 `activated()` 接口。
