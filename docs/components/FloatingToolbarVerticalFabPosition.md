# FloatingToolbarVerticalFabPosition 纵向 FAB 位置

[概览](https://m3.material.io/components/toolbars/overview) · [规格与令牌](https://m3.material.io/components/toolbars/specs) · [指南](https://m3.material.io/components/toolbars/guidelines) · [无障碍](https://m3.material.io/components/toolbars/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/FloatingToolbarVerticalFabPosition) · [源码](../../src/components/FloatingToolbarVerticalFabPosition/FloatingToolbarVerticalFabPosition.qml) · [组件总览](../components.md)

![纵向悬浮工具栏：上方展开、下方收起。每个主题内后两列示范底部及顶部 FAB](../screenshots/Toolbars/Vertical.png)

对应 Compose Material 3 1.5.0 的 value class，QML 枚举值 Top / Bottom。VerticalFloatingToolbar.floatingActionButtonPosition 默认 Bottom，不因 RTL 改变上下位置。

仅有 floatingActionButton 时生效。展开时栏和 FAB 间隔 8 dp，收起只留 FAB，外部布局占位保持不变。无自身焦点或可视状态，参见 [VerticalFloatingToolbar](VerticalFloatingToolbar.md)。
