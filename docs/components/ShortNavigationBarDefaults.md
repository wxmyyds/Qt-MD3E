# ShortNavigationBarDefaults 短导航栏默认值

[组件总览](../components.md) · [概览](https://m3.material.io/components/navigation-bar/overview) · [指南](https://m3.material.io/components/navigation-bar/guidelines) · [规格](https://m3.material.io/components/navigation-bar/specs) · [无障碍](https://m3.material.io/components/navigation-bar/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [QML 源码](../../src/components/ShortNavigationBarDefaults/ShortNavigationBarDefaults.qml)

![宿主示例：等分、居中和无文字的短导航栏](../screenshots/ShortNavigationBar/Arrangements.png)

[ShortNavigationBar](ShortNavigationBar.md) 的 QML 单例。四个只读属性分别为 `containerColor: color`（`surfaceContainer`）、`contentColor: color`（`onSurfaceVariant`）、`windowInsets: rect`（`Qt.rect(0, 0, 0, 0)`）和 `arrangement: int`（[EqualWeight](ShortNavigationBarArrangement.md)）。

安全区不会自动从系统窗口推导。单独修改目的地图标或指示器时使用 [ShortNavigationBarItemDefaults](ShortNavigationBarItemDefaults.md)，不要把底色当作前景色。
