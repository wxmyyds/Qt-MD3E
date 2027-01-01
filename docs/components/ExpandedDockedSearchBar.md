# ExpandedDockedSearchBar 一体式停靠搜索

[组件总览](../components.md) · [概览](https://m3.material.io/components/search/overview) · [指南](https://m3.material.io/components/search/guidelines) · [规格](https://m3.material.io/components/search/specs) · [无障碍](https://m3.material.io/components/search/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [C++ 声明](../../src/components/ExpandedDockedSearchBar/ExpandedDockedSearchBar.h) · [共享实现](../../src/components/SearchBar/SearchOverlay.cpp)

适用于搜索时仍需看到页面上下文的窗口。输入框与结果区共用一个圆角容器，中间绘制 [HorizontalDivider](HorizontalDivider.md)。若希望输入胶囊与结果分开，使用 [ExpandedDockedSearchBarWithGap](ExpandedDockedSearchBarWithGap.md)。

![一体式停靠搜索与结果列表](../screenshots/SearchBar/Docked.png)

- 必填 `state: SearchBarState`、`inputField: Component` 和 `content: Component`。前两者与 [SearchBar](SearchBar.md) 共享；结果根项提供 `implicitHeight`，长列表用 `ListView` 实现滚动。
- `shape: real` 默认 28 dp。`colors` 默认为 [SearchBarDefaults.colors()](SearchBarColors.md)，容器 `surfaceContainerHigh`，分隔线 `outlineVariant`。`tonalElevation`、`shadowElevation` 均默认为 0，无默认阴影。
- 输入区高 56 dp。按入口宽度加 24 dp 计算展开宽度，通常在 360–720 dp 之间，若空间不足则保留左右各 12 dp 边距。结果区期望高度至少 240 dp，受窗口高度的 2/3 及下方空间限制。
- `properties` 是带 `dismissOnBackPress` 和 `dismissOnClickOutside` 的 `QtObject`，两者默认均为 `true`。Qt Quick 弹层不绘制暗色遮罩，但阻止操作背景；Esc、返回键或点击弹层外收起。收起后恢复入口焦点。输入、键盘、读屏与动画见 [SearchBarInputField](SearchBarDefaults.md) 和 [SearchBarState](SearchBarState.md)。
