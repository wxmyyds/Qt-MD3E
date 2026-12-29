# BottomAppBarState 停靠栏滚动状态

[概览](https://m3.material.io/components/toolbars/overview) · [规格与令牌](https://m3.material.io/components/toolbars/specs) · [指南](https://m3.material.io/components/toolbars/guidelines) · [无障碍](https://m3.material.io/components/toolbars/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/BottomAppBarState) · [源码](../../src/components/BottomAppBarState/BottomAppBarState.qml) · [组件总览](../components.md)

![宿主示例：停靠工具栏的两种排列](../screenshots/Toolbars/Docked.png)

对应 Compose Material 3 1.5.0。非可视对象，不增加焦点或朗读节点，由 BottomAppBarDefaults.ExitAlwaysScrollBehavior 持有并可替换。

| 属性 | 默认值与说明 |
| --- | --- |
| initialHeightOffsetLimit | -Number.MAX_VALUE，测量前的下限 |
| initialHeightOffset | 0，初始栏偏移 |
| initialContentOffset | 0，初始内容位移 |
| heightOffsetLimit | 组件测量后的负完整高度，含安全区 |
| heightOffset | 在 heightOffsetLimit 到 0 之间钳制，0 完整显示 |
| contentOffset | 内容累计位移，向后阅读通常为负 |
| collapsedFraction | 只读，heightOffset / heightOffsetLimit；无滚动行程时为 0 |

直接修改 heightOffset 可恢复位置，重新测量保留比例；不要让业务层持续覆盖行为正在更新的状态。Qt 生命周期已经保持对象，不提供 remember / Saver 二次接口。行为和示例见 [BottomAppBarDefaults](BottomAppBarDefaults.md)。
