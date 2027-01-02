# SearchTopAppBarColors 搜索应用栏配色

[组件总览](../components.md) · [概览](https://m3.material.io/components/search/overview) · [指南](https://m3.material.io/components/search/guidelines) · [规格](https://m3.material.io/components/search/specs) · [无障碍](https://m3.material.io/components/search/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [C++ 源码](../../src/components/SearchTopAppBarColors/SearchTopAppBarColors.cpp)

![宿主示例：搜索应用栏，最后一行为正文滚动后的颜色](../screenshots/SearchBar/AppBar.png)

[SearchTopAppBar](SearchTopAppBar.md) 使用 [SearchBarDefaults.searchTopAppBarColors(overrides)](SearchBarDefaults.md) 创建此对象。`copy(overrides = {})` 默认深复制 `searchBarColors` 及其 `inputFieldColors`。若调用 `copy({ searchBarColors: custom })`，副本直接引用传入的 `custom` 对象。

| 字段 | 默认值 |
| --- | --- |
| `searchBarColors` | [SearchBarColors](SearchBarColors.md)，其中 `containerColor` 为 `surfaceContainer` |
| `scrolledSearchBarContainerColor` | `surfaceContainerHighest` |
| `appBarContainerColor`、`scrolledAppBarContainerColor` | `surface`、`surfaceContainer` |
| `appBarNavigationIconColor`、`appBarActionIconColor` | `onSurface`、`onSurfaceVariant` |

除 `searchBarColors` 外均为 `color`。滚动只切换应用栏与输入胶囊的容器颜色，不额外添加阴影。输入框的前景与光标由 [SearchBarInputField](SearchBarDefaults.md) 单独控制。
