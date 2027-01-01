# WideNavigationRailItemDefaults 导航轨项默认值

[组件总览](../components.md) · [概览](https://m3.material.io/components/navigation-rail/overview) · [指南](https://m3.material.io/components/navigation-rail/guidelines) · [规格](https://m3.material.io/components/navigation-rail/specs) · [无障碍](https://m3.material.io/components/navigation-rail/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [C++ 声明](../../src/components/WideNavigationRailItemDefaults/WideNavigationRailItemDefaults.h) · [实现](../../src/components/WideNavigationRailItemDefaults/WideNavigationRailItemDefaults.cpp)

![宿主示例：常驻导航轨折叠与展开](../screenshots/WideNavigationRail/Inline.png)

[导航轨项](WideNavigationRailItem.md) 使用的 QML 单例。

| 函数 | 返回值 |
| --- | --- |
| `iconPositionFor(railExpanded)` | 展开时为 [NavigationItemIconPosition.Start](NavigationItemIconPosition.md)，折叠为 `Top`。 |
| `indicatorPadding(railExpanded)` | 返回 `{horizontal: 16, vertical: 16}`（展开）或 `{horizontal: 16, vertical: 4}`（折叠）；`Top` 布局使用固定的 56 × 32 dp 胶囊。 |
| `colors(overrides = {})` | 新的 [NavigationItemColors](NavigationItemColors.md)。 |
