# ExpandedDockedSearchBarWithGap 停靠搜索

[组件总览](../components.md) · [Search 用法与交互](SearchBar.md) · [官方规格](https://m3.material.io/components/search/specs) · [无障碍](https://m3.material.io/components/search/accessibility) · [C++ 声明](../../src/components/ExpandedDockedSearchBarWithGap/ExpandedDockedSearchBarWithGap.h) · [共享实现](../../src/components/SearchBar/SearchOverlay.cpp)

![独立的输入胶囊与下拉结果面板](../screenshots/SearchBar/DockedWithGap.png)

适用于中宽和宽窗口。与 [SearchBar](SearchBar.md) 共享必填的 `state` 和 `inputField`。另需 `content: Component` 提供建议或结果，根项用 `implicitHeight` 表示期望高度，超出可见区域的内容会裁剪；可在插槽中使用 `ListView` 提供滚动。

- 搜索条和结果区使用 `colors.containerColor`（`surfaceContainerHigh`）。`shape` 默认 28，`dropdownShape` 默认 12，`dropdownGapSize` 默认 2，`dropdownScrimColor` 默认 32% `scrim`。`tonalElevation` 和 `shadowElevation` 默认 0，无投影。
- 宽 360–720，空间不足时按窗口收窄。结果区的期望高度至少 240 dp，实际不超过下方可用空间和窗口高度的 1/2（Compose 1.5.0 带间隙布局）。[一体式停靠搜索](ExpandedDockedSearchBar.md)的上限为 2/3。
- `properties.dismissOnClickOutside` 和 `properties.dismissOnBackPress` 默认 true。点击遮罩或按 Esc/返回键收起，收起后焦点交回入口。展开时阻止操作背景。动效见 [SearchBarState](SearchBarState.md)，输入反馈、RTL 与无障碍见 [SearchBarInputField](SearchBarDefaults.md)。
