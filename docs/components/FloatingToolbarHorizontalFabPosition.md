# FloatingToolbarHorizontalFabPosition 横向 FAB 位置

[概览](https://m3.material.io/components/toolbars/overview) · [规格与令牌](https://m3.material.io/components/toolbars/specs) · [指南](https://m3.material.io/components/toolbars/guidelines) · [无障碍](https://m3.material.io/components/toolbars/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/FloatingToolbarHorizontalFabPosition) · [源码](../../src/components/FloatingToolbarHorizontalFabPosition/FloatingToolbarHorizontalFabPosition.qml) · [组件总览](../components.md)

![横向悬浮工具栏：每个主题内左列展开、右列收起。前两行为标准和鲜明栏，后两行带配套 FAB](../screenshots/Toolbars/Horizontal.png)

对应 Compose Material 3 1.5.0 的 value class，QML 枚举值 Start / End。HorizontalFloatingToolbar.floatingActionButtonPosition 默认 End：LTR 尾侧在右，RTL 在左。Start 相反。

仅有 floatingActionButton 时生效，不改变按钮回调或语义。展开时与栏体间隔 8 dp，收起时 FAB 留在指定边，不通过重新锚定导致跳动。无自身焦点或可视状态，参见 [HorizontalFloatingToolbar](HorizontalFloatingToolbar.md)。
