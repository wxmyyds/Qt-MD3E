# SearchBarState 搜索展开状态

[组件总览](../components.md) · [Search 用法与交互](SearchBar.md) · [官方规格](https://m3.material.io/components/search/specs) · [无障碍](https://m3.material.io/components/search/accessibility) · [源码](../../src/components/SearchBarState/SearchBarState.cpp)

![宿主示例：展开的独立胶囊全屏布局](../screenshots/SearchBar/Contained.png)

对应 Compose Material 3 1.5.0 的 `SearchBarState`。这是非可视对象，负责展开进度，不存储查询文字或搜索结果。一个状态配一个 [SearchBar](SearchBar.md) 和一个当前展开布局。用 QML 对象声明代替 Compose 的 remember 工厂。

| 接口 | 行为 |
| --- | --- |
| `initialValue` | 默认 `M.SearchBarState.Collapsed`，也可用 `M.SearchBarState.Expanded`，只在创建时读取。 |
| `currentValue`、`targetValue` | 只读枚举值。当前进度不超过 0.02 时视为收起；目标为 1 时目标状态为展开。 |
| `progress`、`isAnimating` | 只读，分别为 0–1 的当前进度与是否正在播放位置动画。 |
| `animateToExpanded()`、`animateToCollapsed()` | 从当前进度展开或收起，可中途反向，调用不阻塞。 |
| `snapTo(fraction)` | 停止位置动画，立即定位到给定进度，范围 0–1。 |
| `animationSpecForExpand`、`animationSpecForCollapse` | 包含 `duration`、`type`、`bezierCurve` 的主题动效对象。默认均为 Expressive FastSpatial（项目映射 350 ms）。 |

Qt 仅提供这一种状态对象，默认采用 Contained 搜索条的 FastSpatial。若要使用 Compose 1.5.0 分形态的动效，可绑定 `Appearance.animation` 下的动效对象：标准布局展开为 `expressiveSlowSpatial`、收起为 `expressiveDefaultSpatial`，带间隙布局展开为 `expressiveDefaultSpatial`、收起为 `expressiveFastSpatial`。结果淡入延迟 50 ms，淡入和淡出各 100 ms，统一配置在 `Appearance.search`。键盘、反馈和读屏由搜索条、输入与结果组件负责。
