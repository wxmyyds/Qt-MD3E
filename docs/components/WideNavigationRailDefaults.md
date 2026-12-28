# WideNavigationRailDefaults 导航轨默认值

[组件总览](../components.md) · [概览](https://m3.material.io/components/navigation-rail/overview) · [指南](https://m3.material.io/components/navigation-rail/guidelines) · [规格](https://m3.material.io/components/navigation-rail/specs) · [无障碍](https://m3.material.io/components/navigation-rail/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [QML 源码](../../src/components/WideNavigationRailDefaults/WideNavigationRailDefaults.qml)

![宿主示例：常驻导航轨折叠与展开](../screenshots/WideNavigationRail/Inline.png)

供 [WideNavigationRail](WideNavigationRail.md) 与 [ModalWideNavigationRail](ModalWideNavigationRail.md) 使用的 QML 单例。

- `containerShape` 为 0，`modalContainerShape` 为逻辑末端 16 dp、起始端 0；RTL 时镜像。
- `contentPadding` 为 `{start: 0, top: 44, end: 0, bottom: 0}`，`windowInsets` 为 `Qt.rect(0, 0, 0, 0)`，`arrangement` 为 `Qt.AlignTop`。
- `colors(overrides = {})` 创建 [WideNavigationRailColors](WideNavigationRailColors.md)。
- `modalExpandedNavigationRailProperties` 为默认的[模态关闭策略](ModalWideNavigationRailProperties.md)。
