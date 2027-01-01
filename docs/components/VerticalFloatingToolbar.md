# VerticalFloatingToolbar 纵向悬浮工具栏

[概览](https://m3.material.io/components/toolbars/overview) · [规格与令牌](https://m3.material.io/components/toolbars/specs) · [指南](https://m3.material.io/components/toolbars/guidelines) · [无障碍](https://m3.material.io/components/toolbars/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary#VerticalFloatingToolbar) · [C++ 实现](../../src/components/VerticalFloatingToolbar/VerticalFloatingToolbar.h) · [组件总览](../components.md)

![纵向悬浮工具栏：上方展开、下方收起。每个主题内后两列示范底部及顶部 FAB](../screenshots/Toolbars/Vertical.png)

与 [HorizontalFloatingToolbar](HorizontalFloatingToolbar.md) 共用布局、配色、动效、焦点与滚动实现，公开接口相同，主轴改为纵向。

- 宽至少 64 dp，展开宽度容纳主操作和两端插槽。高按内容计算，全圆角，四边内距 8 dp、项间 4 dp。操作在扣除 start / end 后的区域内居中，RTL 镜像逻辑内距。推荐用于中型及更宽窗口；屏幕边距至少 24 dp，不是横向的 16 dp。不要使用宽型图标按钮。
- floatingActionButtonPosition 使用 [FloatingToolbarVerticalFabPosition](FloatingToolbarVerticalFabPosition.md).Top / Bottom，默认 Bottom。
- 无 FAB 时两端 Component 内容按 Column 排布；收起仅留主操作。有 FAB 时外部跨轴宽至少 80 dp，FAB 56→80 dp，栏体收缩，FAB 保持所在边；外部占位不变。
- 上下方向键在非编辑操作间移动，Tab / Shift+Tab 继续参与全窗口焦点链。FAB 在 Top 时排在主操作前，在 Bottom 时排在主操作后。文本编辑器保留自己的方向键。
- 同屏有导航轨时，工具栏宜放在另一侧。位置由宿主 anchors / 布局控制，不自动更换方向或移动到屏幕边缘。

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.VerticalFloatingToolbar {
    expanded: true
    colors: M.FloatingToolbarDefaults.vibrantFloatingToolbarColors()
    M.IconButton {
        Accessible.name: "撤销"
        onClick: () => {}
        MaterialSymbol { text: "undo" }
    }
    M.IconButton {
        Accessible.name: "重做"
        onClick: () => {}
        MaterialSymbol { text: "redo" }
    }
    M.IconButton {
        Accessible.name: "更多"
        onClick: () => {}
        MaterialSymbol { text: "more_vert" }
    }
}
```

无 FAB 时栏体默认无投影；带 FAB 展开时栏体标高 1 dp，收起为 0。标准和鲜明 FAB 各自绘制 3 dp 投影，悬停为 6 dp。外观取舍及辅助技术限制见 [FloatingToolbarDefaults](FloatingToolbarDefaults.md)。不要在紧凑窗口遮住主要内容；超出高度时由宿主提供溢出菜单。
