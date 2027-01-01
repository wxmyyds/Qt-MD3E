# ExpandedFullScreenSearchBar 分隔式全屏搜索

[组件总览](../components.md) · [概览](https://m3.material.io/components/search/overview) · [指南](https://m3.material.io/components/search/guidelines) · [规格](https://m3.material.io/components/search/specs) · [无障碍](https://m3.material.io/components/search/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [C++ 声明](../../src/components/ExpandedFullScreenSearchBar/ExpandedFullScreenSearchBar.h) · [共享实现](../../src/components/SearchBar/SearchOverlay.cpp)

覆盖当前 Qt 窗口，不切换系统全屏模式。输入区从入口的 56 dp 展开到 72 dp，在下方绘制 [HorizontalDivider](HorizontalDivider.md)。保留胶囊形状的布局见 [ExpandedFullScreenContainedSearchBar](ExpandedFullScreenContainedSearchBar.md)。

![分隔式全屏搜索与结果列表](../screenshots/SearchBar/FullScreen.png)

- 必填 `state: SearchBarState`、`inputField: Component` 和 `content: Component`。前两者与 [SearchBar](SearchBar.md) 共享。结果区占据输入区下方的剩余空间；超出内容需要结果组件自行提供滚动。
- `collapsedShape: real` 默认 28 dp，展开过程中输入区过渡到直角；`fullScreenShape: real` 默认 0，当前作用于结果区。`windowInsets: rect` 默认 `Qt.rect(0, 0, 0, 0)`，按左、上、右、下传入安全区。
- `colors` 默认为 [SearchBarDefaults.colors()](SearchBarColors.md)，`surfaceContainerHigh` 背景，`outlineVariant` 分隔线。`tonalElevation`、`shadowElevation` 默认均为 0，无默认阴影。
- `properties.dismissOnBackPress` 默认为 `true`，按 Esc 或返回键收起；没有外部点击区域。在输入框提供带名称的返回操作。展开后聚焦输入框，向下键可进入建议区。详见 [SearchBarInputField](SearchBarDefaults.md) 与 [SearchBarState](SearchBarState.md)。
