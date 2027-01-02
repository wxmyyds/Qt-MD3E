# NavigationItemColors 导航目的地配色

[组件总览](../components.md) · [概览](https://m3.material.io/components/navigation-bar/overview) · [指南](https://m3.material.io/components/navigation-bar/guidelines) · [规格](https://m3.material.io/components/navigation-bar/specs) · [无障碍](https://m3.material.io/components/navigation-bar/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [C++ 源码](../../src/components/NavigationItemColors/NavigationItemColors.cpp)

![宿主示例：短导航栏的图文和选中配色](../screenshots/ShortNavigationBar/Arrangements.png)

[短导航栏项](ShortNavigationBarItem.md)和[宽导航轨项](WideNavigationRailItem.md)共享的颜色对象，通过 `ShortNavigationBarItemDefaults.colors()` 或 `WideNavigationRailItemDefaults.colors()` 创建。`copy(overrides = {})` 返回替换指定字段的副本，不修改原对象。

| 可写 `color` 字段 | 默认值 |
| --- | --- |
| `selectedIndicatorColor` | `secondaryContainer` |
| `selectedIconColor`、`selectedTextColorStartIconPosition` | `onSecondaryContainer` |
| `selectedTextColor` | `secondary`，用于图标在上的标签 |
| `unselectedIconColor`、`unselectedTextColor` | `onSurfaceVariant` |
| `disabledIconColor`、`disabledTextColor` | `onSurfaceVariant`，不透明度 38% |

`resolveIcon(enabled, selected)`、`resolveText(enabled, selected, startPosition = false)` 返回相应状态下的图标和标签色，禁用优先。自定义图文组合时可读取插槽父项的 `contentColor`。
