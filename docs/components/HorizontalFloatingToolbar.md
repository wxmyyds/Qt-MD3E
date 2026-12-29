# HorizontalFloatingToolbar 横向悬浮工具栏

按内容定宽，在正文上方显示页面相关操作；适合编辑、阅读和媒体控制。与停靠栏不同，不占整屏宽度。API 对照 Compose Material 3 **1.5.0** 的两个重载，QML 以一个类型表达。

![横向悬浮工具栏：每个主题内左列展开、右列收起。前两行为标准和鲜明栏，后两行带配套 FAB](../screenshots/Toolbars/Horizontal.png)

[概览](https://m3.material.io/components/toolbars/overview) · [规格与令牌](https://m3.material.io/components/toolbars/specs) · [指南](https://m3.material.io/components/toolbars/guidelines) · [无障碍](https://m3.material.io/components/toolbars/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary#HorizontalFloatingToolbar) · [源码](../../src/components/HorizontalFloatingToolbar/HorizontalFloatingToolbar.qml) · [组件总览](../components.md)

## 用法

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.HorizontalFloatingToolbar {
    id: bar
    property bool bold: true
    expanded: true
    M.IconButton {
        Accessible.name: "撤销"
        onClick: () => {}
        MaterialSymbol { text: "undo" }
    }
    M.FilledTonalIconToggleButton {
        Accessible.name: "加粗"
        checked: bar.bold
        onCheckedChange: value => bar.bold = value
        MaterialSymbol { text: "format_bold" }
    }
    M.IconButton {
        Accessible.name: "更多"
        onClick: () => {}
        MaterialSymbol { text: "more_vert" }
    }
}
```

## 公开接口

| 属性 | 类型与默认值 | 说明 |
| --- | --- | --- |
| expanded | 必填 bool | 宿主控制展开状态，不由组件擅自改变。 |
| content | 默认内容列表 | 直接声明主操作，不传 Component。无 FAB 时收起后仍显示；带 FAB 时跟随收起。 |
| leadingContent / trailingContent | Component，null | 无 FAB 模式的前后内容。可用 Row 声明多个操作；收起时移除交互并收缩。 |
| floatingActionButton | Component，null | 有 FAB 模式，建议用 FloatingToolbarDefaults.StandardFloatingActionButton / VibrantFloatingActionButton。与两端插槽互斥，不混用。 |
| floatingActionButtonPosition | [FloatingToolbarHorizontalFabPosition](FloatingToolbarHorizontalFabPosition.md)，End | 逻辑起侧或尾侧；RTL 镜像。 |
| colors | FloatingToolbarColors，标准主题色 | 标准 / 鲜明工厂见 [FloatingToolbarDefaults](FloatingToolbarDefaults.md)。 |
| contentPadding | 对象，四边 8 | start / top / end / bottom，按逻辑方向，跨轴在扣除内距后的区域内居中。 |
| shape | real，全圆角 | 容器圆角半径，实际限制在短边的一半内。 |
| animationSpec | QtObject，FastSpatial | 仅带 FAB 时使用，包含 duration、type、bezierCurve。无 FAB 时按官方重载使用主题默认动效。 |
| expandedShadowElevation | real，无 FAB 为 0、有 FAB 为 1 | 展开时栏体投影标高。 |
| collapsedShadowElevation | real，0 | 收起时栏体投影标高。为 0 可去掉栏体投影，不改变 FAB。 |
| scrollBehavior | FloatingToolbarScrollBehavior，null | 固定，或 [整栏滚动出屏](FloatingToolbarScrollBehavior.md)。 |

## 外观与状态

栏高至少 64 dp，全圆角，内部项间隔 4 dp，四边内距 8 dp，子操作最小目标 48×48 dp。宿主留横向至少 16 dp 外边距；宽度不能大于可用区域，空间不足由宿主菜单收纳。自定义子项用 implicitWidth / implicitHeight 或 Layout.preferredWidth / preferredHeight 定义自然尺寸，不自行设置受管理的坐标或 anchors。不要在悬浮栏中使用方形填充图标按钮。

无 FAB 模式：展开高度同时容纳主操作和两端内容。expanded 为 false 时，两端插槽各自在自己的区域内收缩，保留主操作；收起时焦点移到主操作。两端操作完全展开前不参与鼠标、触摸、键盘或无障碍导航。

有 FAB 模式：展开栏高 64 dp，外部布局跨轴保留 80 dp；FAB 56×56 dp，与栏间隔 8 dp。收起只显示 80×80 dp FAB，圆角 16→20 dp，图标 24→28 dp；保留完整布局占位及 FAB 所在边，避免重新锚定跳动。主操作的焦点转交 FAB，保留键盘或鼠标焦点来源。重新展开不会主动抢回焦点。FAB 在 Start 时先于主操作进入 Tab 顺序，在 End 时位于最后。

配色、状态层、键盘及无障碍与 [FlexibleBottomAppBar](FlexibleBottomAppBar.md) 相同，标准 / 鲜明的选中项与 FAB 色见 [FloatingToolbarColors](FloatingToolbarColors.md)。工具栏容器无交互状态层，不因子按钮悬停提升整个栏体投影。无 FAB 时栏体默认无投影。带 FAB 时展开栏体默认投影标高 1 dp，收起为 0。FAB 独立绘制 3 dp 投影，仅悬停时为 6 dp。

## 动效与滚动

FastSpatial 350 ms 处理主轴尺寸及位置，可过冲；透明度限制在 0–1，不把尺寸动画硬截成直线。快速反复切换从当前帧继续。FAB 尺寸、形状和图标同时变化。颜色和交互过渡沿用子组件与主题令牌。

滚动时任选一种：固定；scrollBehavior 让整栏出屏并反向恢复；FloatingToolbarDefaults.VerticalNestedScroll 以默认 40 dp 阈值发送 expand / collapse，由宿主更新 expanded。不要同时收起和出屏。居中停靠屏幕边缘的带 FAB 栏适合整栏移出，而非只留下偏在一侧的 FAB。

## 差异与限制

已确认按 Compose 1.5.0 源码使用上述投影、标准 FAB 的 `primaryContainer` 和标准栏内容的 `onSurface`，与令牌的区别见 [FloatingToolbarDefaults](FloatingToolbarDefaults.md)。Compose Modifier、组合作用域通过 Qt 的布局和内容列表表达。自动溢出 AppBarRow、Android 触摸探索检测、任意 Android 自定义辅助操作及嵌套滚动消费链不在本轮范围。辅助技术启用时由宿主保持展开并移除自动滚动行为；未使用真实读屏验证。
