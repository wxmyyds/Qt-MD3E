# ShortNavigationBarItemDefaults 短导航栏项默认值

[组件总览](../components.md) · [概览](https://m3.material.io/components/navigation-bar/overview) · [指南](https://m3.material.io/components/navigation-bar/guidelines) · [规格](https://m3.material.io/components/navigation-bar/specs) · [无障碍](https://m3.material.io/components/navigation-bar/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [C++ 声明](../../src/components/ShortNavigationBarItemDefaults/ShortNavigationBarItemDefaults.h) · [实现](../../src/components/ShortNavigationBarItemDefaults/ShortNavigationBarItemDefaults.cpp)

![宿主示例：等分、居中和无文字的短导航栏](../screenshots/ShortNavigationBar/Arrangements.png)

单例工厂 `M.ShortNavigationBarItemDefaults.colors(overrides = {})` 返回 [NavigationItemColors](NavigationItemColors.md)。以对象传入需要覆盖的颜色，其余沿用主题；例如在 [ShortNavigationBarItem](ShortNavigationBarItem.md) 内指定：

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

M.ShortNavigationBarItem {
    selected: true
    onClick: () => {}
    icon: MaterialSymbol { text: "home" }
    label: Text { text: qsTr("Home") }
    iconPosition: M.NavigationItemIconPosition.Start
    colors: M.ShortNavigationBarItemDefaults.colors({
        selectedIndicatorColor: Theme.colors.tertiaryContainer,
        selectedIconColor: Theme.colors.onTertiaryContainer,
        selectedTextColorStartIconPosition: Theme.colors.onTertiaryContainer
    })
}
```

`Top` 的标签在指示器外，单独使用 `selectedTextColor`。
