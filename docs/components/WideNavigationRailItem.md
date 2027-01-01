# WideNavigationRailItem 宽导航轨项

[组件总览](../components.md) · [概览](https://m3.material.io/components/navigation-rail/overview) · [指南](https://m3.material.io/components/navigation-rail/guidelines) · [规格](https://m3.material.io/components/navigation-rail/specs) · [无障碍](https://m3.material.io/components/navigation-rail/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [C++ 源码](../../src/components/WideNavigationRailItem/WideNavigationRailItem.cpp)

在[常驻](WideNavigationRail.md)和[模态](ModalWideNavigationRail.md)导航轨内使用。必填 `railExpanded: bool` 与 `selected: bool` 分别表示容器展开和页面选中；两者彼此独立。建议绑定 `railExpanded: rail.state.targetValue === M.WideNavigationRailValue.Expanded`。

![同一收件箱的折叠和展开导航轨，左浅右深](../screenshots/WideNavigationRail/Inline.png)

还需提供 `icon: Component` 与 `onClick: var`（无参数函数），可选 `label: Component`（默认 `null`）、`enabled: bool`（默认 `true`）、`interactionSource: QtObject`（默认 `null`，可提供 `hovered/focused/pressed` 布尔属性）。`colors`、`iconPosition`、`indicatorPadding` 的默认值见 [WideNavigationRailItemDefaults](WideNavigationRailItemDefaults.md)。

- 折叠：项高 64 dp，图标 24 dp，胶囊 56 × 32 dp，图标下方的标签使用 `labelMedium`，与胶囊间隔 4 dp。
- 展开：胶囊和项默认高 56 dp，图文间隔 12 dp，标签为 `labelLarge`，胶囊距轨道起始侧 20 dp。
- 图标、文字及胶囊使用 [NavigationItemColors](NavigationItemColors.md)。选中胶囊宽度与透明度按 `Appearance.fastSpatial` 过渡；悬停、键盘焦点显示状态层，焦点环宽 3 dp，按下有涟漪。禁用时不响应输入。

上下键移动焦点，空格、Enter 或点击请求选择。按钮以 `PageTab` 和 `selected` 语义对外暴露；可读名称取 `Accessible.name` 或直接传入的 `Text` 标签。
