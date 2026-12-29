# TopAppBarDefaults 应用栏滚动行为

[组件总览](../components.md) · [概览](https://m3.material.io/components/app-bars/overview) · [指南](https://m3.material.io/components/app-bars/guidelines) · [规格](https://m3.material.io/components/app-bars/specs) · [无障碍](https://m3.material.io/components/app-bars/accessibility) · [源码](../../src/components/TopAppBarDefaults/TopAppBarDefaults.qml)

![宿主示例：小型栏及其滚动后的颜色](../screenshots/TopAppBar/Compact.png)

QML 单例，提供应用栏尺寸、色彩工厂和滚动行为。类型与默认值对应 [Compose Material 3](https://developer.android.com/reference/kotlin/androidx/compose/material3/TopAppBarDefaults) 1.5.0。

## 尺寸与配色

| 只读属性 | 默认值（dp） |
| --- | --- |
| `topAppBarExpandedHeight`、`mediumAppBarCollapsedHeight`、`largeAppBarCollapsedHeight` | 64 |
| `mediumFlexibleAppBarWithoutSubtitleExpandedHeight`、`mediumFlexibleAppBarWithSubtitleExpandedHeight` | 112、136 |
| `largeFlexibleAppBarWithoutSubtitleExpandedHeight`、`largeFlexibleAppBarWithSubtitleExpandedHeight` | 120、152 |
| `windowInsets`、`contentPadding` | `Qt.rect(0, 0, 0, 0)` |

`topAppBarColors()`、`centerAlignedTopAppBarColors()`、`mediumTopAppBarColors()`、`largeTopAppBarColors()` 均接受可选覆盖对象，返回 [TopAppBarColors](TopAppBarColors.md)。

## 滚动行为

滚动工厂在 QML 中声明为内联类型，通过应用栏的 `scrollBehavior` 使用。每个行为对应一个栏和一个 [TopAppBarState](TopAppBarState.md)。

| QML 类型 | 行为 |
| --- | --- |
| `M.TopAppBarDefaults.PinnedScrollBehavior` | 始终保持展开高度，小型栏在内容滚动时改变填色；灵活栏的填色取决于折叠比例。`isPinned` 为 true。 |
| `M.TopAppBarDefaults.EnterAlwaysScrollBehavior` | 向上滚动收起，反向立即恢复。小型栏可完全隐藏。 |
| `M.TopAppBarDefaults.ExitUntilCollapsedScrollBehavior` | 向上收起，回到列表起点再展开，适用于中型和大型灵活栏。 |

```qml
import QtQuick
import MD3E.Components as M

Item {
    width: 360; height: 480
    Flickable {
        id: list
        anchors.fill: parent
        contentHeight: body.y + body.height
        Column {
            id: body; y: bar.expandedHeight
            Repeater {
                model: 30
                Text { required property int index; padding: 16; text: "文件 " + (index + 1) }
            }
        }
    }
    M.MediumFlexibleTopAppBar {
        id: bar; width: parent.width
        title: Text { text: "文件" }
        scrollBehavior: M.TopAppBarDefaults.ExitUntilCollapsedScrollBehavior { flickable: list }
    }
}
```

## 滚动接入与平台差异

- `flickable` 指向 Qt 原生纵向 Flickable 或 ListView，默认 null。把栏覆盖在视口上，正文起始处预留完整展开高度（含换行和安全区），不要随收起过程修改滚动原点。换行或切换副标题引起高度变化时保留收起比例；完全隐藏的小型栏和搜索栏不保留上下内边距或安全区占位。`state` 默认创建，可替换。`canScroll` 用布尔绑定表达是否可滚动，默认 true；`reverseLayout` 默认 false，设为 true 从底端计算距离。
- Qt 观察视口实际位移并排除边界回弹，不提供 Compose 嵌套滚动的事件消费链。惯性和减速由 Flickable 控制，不另设 `flingAnimationSpec`。可收起的栏也能直接上下拖动；释放时按半程吸附，不另启动一轮列表惯性。
- `snapAnimationSpec` 默认为主题 DefaultEffects（200 ms），使用含 `duration`、`type`、`bezierCurve` 的动效对象；null 关闭吸附。固定栏不吸附。非交互状态对象不增加焦点或朗读节点，外观和无障碍见 [TopAppBar](TopAppBar.md)。
