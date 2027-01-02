# ExpandedFullScreenContainedSearchBar 全屏搜索

[组件总览](../components.md) · [Search 用法与交互](SearchBar.md) · [官方规格](https://m3.material.io/components/search/specs) · [无障碍](https://m3.material.io/components/search/accessibility) · [C++ 声明](../../src/components/ExpandedFullScreenContainedSearchBar/ExpandedFullScreenContainedSearchBar.h) · [共享实现](../../src/components/SearchBar/SearchOverlay.cpp)

![全屏搜索：独立胶囊和建议列表](../screenshots/SearchBar/Contained.png)

适用于紧凑窗口。全屏指覆盖当前 Qt 窗口，不改变系统窗口状态。与入口共用必填的 `state` 和 `inputField`。必填 `content: Component` 占据搜索条下方空间，可用 `ListView` 和 [ListItem](ListItem.md) 展示可滚动结果。

- 默认配色来自 [SearchBarDefaults.containedColors()](SearchBarDefaults.md)。与[带分隔线全屏搜索](ExpandedFullScreenSearchBar.md)不同，输入区与结果区之间没有分隔线。全屏背景 `colors.containerColor` 默认为 `surfaceContainerLow`，直角；顶部仍为高 56 的 `surfaceContainerHigh` 胶囊，`collapsedShape` 默认 28。`tonalElevation`、`shadowElevation` 默认 0，无投影。
- 左右边距各 12，顶部和条下间距各 8。`windowInsets` 用 `Qt.rect(left, top, right, bottom)` 表达附加安全边距，默认全零，由宿主传入。
- `properties.dismissOnBackPress` 默认 true，按 Esc 或返回键收起；全屏无外部点击区域。在输入模板中提供可访问的返回操作。建议出现时不要抢走编辑焦点，提交后移焦结果区。动效见 [SearchBarState](SearchBarState.md)，输入反馈和无障碍见 [SearchBarInputField](SearchBarDefaults.md)。
