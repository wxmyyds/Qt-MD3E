# TopAppBarColors 标题应用栏配色

[组件总览](../components.md) · [概览](https://m3.material.io/components/app-bars/overview) · [指南](https://m3.material.io/components/app-bars/guidelines) · [规格](https://m3.material.io/components/app-bars/specs) · [无障碍](https://m3.material.io/components/app-bars/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [C++ 源码](../../src/components/TopAppBarColors/TopAppBarColors.cpp)

![宿主示例：小型栏及其滚动后的颜色](../screenshots/TopAppBar/Compact.png)

供 [TopAppBar](TopAppBar.md)、[CenterAlignedTopAppBar](CenterAlignedTopAppBar.md)、[中型](MediumFlexibleTopAppBar.md)和[大型](LargeFlexibleTopAppBar.md)灵活栏使用。由 [TopAppBarDefaults](TopAppBarDefaults.md) 的配色工厂创建，`copy(overrides = {})` 返回替换指定颜色的副本。

| `color` 字段 | 默认主题角色 |
| --- | --- |
| `containerColor` | `surface` |
| `scrolledContainerColor` | `surfaceContainer` |
| `titleContentColor`、`navigationIconContentColor` | `onSurface` |
| `subtitleContentColor`、`actionIconContentColor` | `onSurfaceVariant` |

`containerColorFor(colorTransitionFraction)` 将参数限制在 0–1 后插值容器的 RGBA 分量。小型栏按正文重叠状态选取端点，灵活栏按折叠比例取色。颜色变化不产生阴影。搜索应用栏使用独立的 [SearchTopAppBarColors](SearchTopAppBarColors.md)。
