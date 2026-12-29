# NavigationItemIconPosition 导航图标位置

[组件总览](../components.md) · [概览](https://m3.material.io/components/navigation-bar/overview) · [指南](https://m3.material.io/components/navigation-bar/guidelines) · [规格](https://m3.material.io/components/navigation-bar/specs) · [无障碍](https://m3.material.io/components/navigation-bar/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [QML 源码](../../src/components/NavigationItemIconPosition/NavigationItemIconPosition.qml)

短导航栏和宽导航轨共享的 `int` 枚举。`Top` 使图标在上、标签在下，胶囊只包住图标；`Start` 将图标置于标签的逻辑起始侧，胶囊同时包住图文，RTL 时图标靠右。没有标签时用 `Top` 可使图标居中。

[短导航栏项](ShortNavigationBarItem.md)默认 `Top`；[宽导航轨项](WideNavigationRailItem.md)默认由 `railExpanded` 在 `Top` 和 `Start` 间切换。

![等宽排列、居中排列和无标签的短导航栏，左浅右深](../screenshots/ShortNavigationBar/Arrangements.png)
