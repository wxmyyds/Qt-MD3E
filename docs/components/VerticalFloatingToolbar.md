# VerticalFloatingToolbar 纵向悬浮工具栏

[概览](https://m3.material.io/components/toolbars/overview) · [规格与令牌](https://m3.material.io/components/toolbars/specs) · [指南](https://m3.material.io/components/toolbars/guidelines) · [无障碍](https://m3.material.io/components/toolbars/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary#VerticalFloatingToolbar) · [源码](../../src/components/VerticalFloatingToolbar/VerticalFloatingToolbar.qml) · [组件总览](../components.md)

与 [HorizontalFloatingToolbar](HorizontalFloatingToolbar.md) 共用布局、配色、动效、焦点与滚动实现，公开接口相同，主轴改为纵向。

- 宽至少 64 dp，展开宽度容纳主操作和两端插槽。高按内容计算，全圆角，四边内距 8 dp、项间 4 dp。操作在扣除 start / end 后的区域内居中，RTL 镜像逻辑内距。推荐用于中型及更宽窗口；屏幕边距至少 24 dp，不是横向的 16 dp。不要使用宽型图标按钮。
- floatingActionButtonPosition 使用 [FloatingToolbarVerticalFabPosition](FloatingToolbarVerticalFabPosition.md).Top / Bottom，默认 Bottom。
- 无 FAB 时两端 Component 内容按 Column 排布；收起仅留主操作。有 FAB 时外部跨轴宽至少 80 dp，FAB 56→80 dp，栏体收缩，FAB 保持所在边；外部占位不变。
- 上下方向键在非编辑操作间移动，Tab / Shift+Tab 继续参与全窗口焦点链。FAB 在 Top 时排在主操作前，在 Bottom 时排在主操作后。文本编辑器保留自己的方向键。
- 同屏有导航轨时，工具栏宜放在另一侧。位置由宿主 anchors / 布局控制，不自动更换方向或移动到屏幕边缘。

```qml
import QtQuick
import MD3E.Components as M

M.VerticalFloatingToolbar {
    expanded: true
    colors: M.FloatingToolbarDefaults.vibrantFloatingToolbarColors()
    M.IconButton { text: "撤销"; iconName: "undo"; variant: "standard" }
    M.IconButton { text: "重做"; iconName: "redo"; variant: "standard" }
    M.IconButton { text: "更多"; iconName: "more_vert"; variant: "standard" }
}
```

状态、可见投影、默认值与 Compose 的已确认差异，以及辅助技术限制，见横向工具栏文档。不要在紧凑窗口遮住主要内容；超出高度时由宿主提供溢出菜单。
