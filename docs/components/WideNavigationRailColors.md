# WideNavigationRailColors 导航轨容器配色

[组件总览](../components.md) · [概览](https://m3.material.io/components/navigation-rail/overview) · [指南](https://m3.material.io/components/navigation-rail/guidelines) · [规格](https://m3.material.io/components/navigation-rail/specs) · [无障碍](https://m3.material.io/components/navigation-rail/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [C++ 源码](../../src/components/WideNavigationRailColors/WideNavigationRailColors.cpp)

![宿主示例：常驻导航轨折叠与展开](../screenshots/WideNavigationRail/Inline.png)

使用 [WideNavigationRailDefaults.colors(overrides)](WideNavigationRailDefaults.md) 创建。`copy(overrides = {})` 返回副本。以下字段均为 `color`：

| 字段 | 默认值 |
| --- | --- |
| `containerColor` | `surface` |
| `contentColor`、`modalContentColor` | `onSurfaceVariant` |
| `modalContainerColor` | `surfaceContainer` |
| `modalScrimColor` | `scrim`，32% 不透明度 |

容器使用相应的背景色与遮罩色。头部插槽通过 `parent.contentColor` 提供普通或模态内容色，默认 `IconButton` 可继承该颜色。自定义内容可显式绑定前景色。目的地图文和选中胶囊由 [NavigationItemColors](NavigationItemColors.md) 控制。
