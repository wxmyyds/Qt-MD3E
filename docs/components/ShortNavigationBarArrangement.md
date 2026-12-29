# ShortNavigationBarArrangement 短导航栏排列方式

[组件总览](../components.md) · [概览](https://m3.material.io/components/navigation-bar/overview) · [指南](https://m3.material.io/components/navigation-bar/guidelines) · [规格](https://m3.material.io/components/navigation-bar/specs) · [无障碍](https://m3.material.io/components/navigation-bar/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [QML 源码](../../src/components/ShortNavigationBarArrangement/ShortNavigationBarArrangement.qml)

[ShortNavigationBar](ShortNavigationBar.md) 的 `arrangement` 枚举，值为 `int`。与图标相对标签的[摆放方式](NavigationItemIconPosition.md)相互独立。

- `EqualWeight`（默认）：可见项等分扣除安全区后的全部宽度。
- `Centered`：两侧留出相等空白，再等分中间区域。3、4、5 项时每侧分别留出可用宽度的 20%、15%、10%。

![等宽排列、居中排列和无标签的短导航栏，左浅右深](../screenshots/ShortNavigationBar/Arrangements.png)
