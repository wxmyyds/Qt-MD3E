# TopAppBarState 标题应用栏滚动状态

[组件总览](../components.md) · [概览](https://m3.material.io/components/app-bars/overview) · [指南](https://m3.material.io/components/app-bars/guidelines) · [规格](https://m3.material.io/components/app-bars/specs) · [无障碍](https://m3.material.io/components/app-bars/accessibility) · [C++ 实现](../../src/components/TopAppBarState/TopAppBarState.h)

![宿主示例：中、大型应用栏展开与收起](../screenshots/TopAppBar/Flexible.png)

Compose Material 3 1.5.0 的非可视状态，传给 [滚动行为](TopAppBarDefaults.md) 的 `state`。独立声明可在重新创建应用栏时保留状态。它不绘制、获取焦点或单独播报。

- `initialHeightOffsetLimit` 默认是负的最大实数，`initialHeightOffset`、`initialContentOffset` 默认 0。
- `heightOffsetLimit` 为非正的收起边界；挂载后由应用栏测量。`heightOffset` 可写，限制在边界与 0 之间。`contentOffset` 为内容偏移，连接视口后以实际位置为准。
- 只读 `collapsedFraction` 表示收起比例，`overlappedFraction` 表示正文重叠比例，范围均为 0–1。固定栏可以只发生重叠而不收起。颜色与交互见 [TopAppBar](TopAppBar.md)。
