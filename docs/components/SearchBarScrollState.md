# SearchBarScrollState 搜索应用栏滚动状态

[组件总览](../components.md) · [概览](https://m3.material.io/components/app-bars/overview) · [指南](https://m3.material.io/components/app-bars/guidelines) · [规格](https://m3.material.io/components/app-bars/specs) · [无障碍](https://m3.material.io/components/app-bars/accessibility) · [源码](../../src/components/SearchBarScrollState/SearchBarScrollState.qml)

![宿主示例：搜索应用栏，最后一行为正文滚动后的颜色](../screenshots/SearchBar/AppBar.png)

Compose Material 3 1.5.0 的非可视状态。传给 `M.SearchBarDefaults.EnterAlwaysSearchBarScrollBehavior` 的 `scrollState`，默认由行为创建。它只管理 [SearchTopAppBar](SearchTopAppBar.md) 的滚动位置，不替代 [SearchBarState](SearchBarState.md)，没有额外的视觉或无障碍节点。

- `initialScrollOffsetLimit` 默认是负的最大实数，`initialScrollOffset` 和 `initialContentOffset` 默认 0。
- 挂载后根据栏的高度设置 `scrollOffsetLimit`。可写 `scrollOffset` 在该下限与 0 之间，0 表示完整显示。`contentOffset` 记录内容偏移。
- `flickable`、`canScroll`、`reverseLayout`、`snapAnimationSpec` 和 Qt 惯性适配见[滚动行为](TopAppBarDefaults.md)。用 `scrollBehavior: M.SearchBarDefaults.EnterAlwaysSearchBarScrollBehavior { flickable: list }` 连接视口。
