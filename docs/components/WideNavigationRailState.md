# WideNavigationRailState 导航轨展开状态

[组件总览](../components.md) · [概览](https://m3.material.io/components/navigation-rail/overview) · [指南](https://m3.material.io/components/navigation-rail/guidelines) · [规格](https://m3.material.io/components/navigation-rail/specs) · [无障碍](https://m3.material.io/components/navigation-rail/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [QML 源码](../../src/components/WideNavigationRailState/WideNavigationRailState.qml)

![宿主示例：常驻导航轨折叠与展开](../screenshots/WideNavigationRail/Inline.png)

[WideNavigationRail](WideNavigationRail.md) 和 [ModalWideNavigationRail](ModalWideNavigationRail.md) 的 `state` 接受此对象。初始化时读取 `initialValue: int`，默认 [WideNavigationRailValue.Collapsed](WideNavigationRailValue.md)。此状态不保存当前选中的页面。

- `targetValue` 是请求到达的状态，适合用于导航项的 `railExpanded` 绑定；`currentValue` 在动效完成时更新。`isAnimating` 是只读布尔值。
- `expand()`、`collapse()` 和 `toggle()` 按 `Appearance.defaultSpatial` 过渡；动画中反向调用从当前进度继续。
- `snapTo(value)` 中止动画并同步设置当前状态与目标状态。请通过方法控制切换，不要直接赋值给 `targetValue` 或 `currentValue`。
