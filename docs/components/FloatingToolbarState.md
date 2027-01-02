# FloatingToolbarState 悬浮栏滚动状态

[概览](https://m3.material.io/components/toolbars/overview) · [规格与令牌](https://m3.material.io/components/toolbars/specs) · [指南](https://m3.material.io/components/toolbars/guidelines) · [无障碍](https://m3.material.io/components/toolbars/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/FloatingToolbarState) · [C++ 实现](../../src/components/FloatingToolbarState/FloatingToolbarState.h) · [组件总览](../components.md)

![宿主示例：横向悬浮栏的展开与收起，整栏出屏是独立行为](../screenshots/Toolbars/Horizontal.png)

对应 Compose Material 3 1.5.0，非可视对象，不添加焦点节点。服务整栏移出行为；展开 / 收起是宿主 expanded 状态，和此对象的屏幕位移分开。

| 属性 | 默认值与说明 |
| --- | --- |
| initialOffsetLimit | -Number.MAX_VALUE，未测量前的偏移下限 |
| initialOffset | 0 |
| initialContentOffset | 0 |
| offsetLimit | 栏到目标父区域边缘的负完整行程，布局时更新 |
| offset | 钳制在 offsetLimit 到 0，0 完整显示 |
| contentOffset | 被观察的纵向内容位移 |

方向通过 FloatingToolbarScrollBehavior.exitDirection 决定。横向移出也响应纵向正文滚动，RTL 下逻辑 Start / End 镜像。重设位置 / 父区域尺寸时保持收起比例，不把布局变化当成滚动。见 [FloatingToolbarScrollBehavior](FloatingToolbarScrollBehavior.md)。不提供 Compose remember / Saver，持有和恢复使用 QML 对象生命周期。
