# WideNavigationRailValue 导航轨状态值

[组件总览](../components.md) · [概览](https://m3.material.io/components/navigation-rail/overview) · [指南](https://m3.material.io/components/navigation-rail/guidelines) · [规格](https://m3.material.io/components/navigation-rail/specs) · [无障碍](https://m3.material.io/components/navigation-rail/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [QML 源码](../../src/components/WideNavigationRailValue/WideNavigationRailValue.qml)

![宿主示例：常驻导航轨折叠与展开](../screenshots/WideNavigationRail/Inline.png)

[WideNavigationRailState](WideNavigationRailState.md) 的 `int` 枚举：`Collapsed` 为折叠，`Expanded` 为展开。示例：

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.WideNavigationRail {
    id: rail
    height: 320
    state: M.WideNavigationRailState { initialValue: M.WideNavigationRailValue.Expanded }
    M.WideNavigationRailItem {
        railExpanded: rail.state.targetValue === M.WideNavigationRailValue.Expanded
        selected: true
        onClick: () => {}
        icon: MaterialSymbol { text: "home" }
        label: Text { text: qsTr("Home") }
    }
}
```

[模态导航轨](ModalWideNavigationRail.md)的 `hideOnCollapse` 决定折叠后是否保留窄轨；不引入额外的隐藏状态。
