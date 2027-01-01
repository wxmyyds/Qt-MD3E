# TabRowDefaults 选项卡栏默认值

[组件总览](../components.md) · [概览](https://m3.material.io/components/tabs/overview) · [指南](https://m3.material.io/components/tabs/guidelines) · [规格](https://m3.material.io/components/tabs/specs) · [无障碍](https://m3.material.io/components/tabs/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [C++ 声明](../../src/components/TabRowDefaults/TabRowDefaults.h) · [实现](../../src/components/TabRowDefaults/TabRowDefaults.cpp)

![固定栏：上下图文、纯文字、纯图标、自定义徽标内容、次栏前置图标](../screenshots/Tabs/Fixed.png)

对应 Compose Material 3 1.5.0 的选项卡栏默认配置。QML 单例，默认值来自 Appearance.tabs；不持有选中或滚动状态。

| 只读属性 | 默认值 |
| --- | --- |
| primaryContainerColor、secondaryContainerColor | surface |
| primaryContentColor、secondaryContentColor | primary、onSurface |
| scrollableTabRowEdgeStartPadding、scrollableTabRowMinTabWidth | 52、90 dp |
| primaryIndicator | Component，primary，上圆角 3 dp，高 3 dp，最短 24 dp |
| secondaryIndicator | Component，primary，直角，高 3 dp，整项宽 |

## 自定义指示器

`M.TabRowPrimaryIndicator` 和 `M.TabRowSecondaryIndicator` 可直接在 `indicator` 中实例化。前者可通过 `shape: real` 修改顶部圆角，两者都可设置 `color` 与 `implicitHeight`。

QML 使用 Component 代替 Compose 的指示器函数，位置与宽度由栏提供。插槽根项可从 `parent.selectedTabIndex`、`parent.tabPositions` 读取索引和位置列表，每项包含 left、right、width、contentWidth（栏内容坐标，已镜像，单位 dp）。这对应 Compose 的 TabPosition 和 TabIndicatorScope 所需布局信息，不需要 Modifier。设置 implicitHeight 指定高度。指示器不单独获得焦点或响应点击。

```qml
import QtQuick
import MD3E.Components as M

M.PrimaryTabRow {
    id: row
    width: 320
    selectedTabIndex: 0
    indicator: Rectangle {
        implicitHeight: 3
        radius: 1.5
        color: M.TabRowDefaults.primaryContentColor
    }
    M.Tab { selected: row.selectedTabIndex === 0; onClick: () => row.selectedTabIndex = 0; text: Text { text: "全部" } }
    M.Tab { selected: row.selectedTabIndex === 1; onClick: () => row.selectedTabIndex = 1; text: Text { text: "收藏" } }
}
```

位置与宽度使用 Expressive DefaultSpatial（500 ms 的主题曲线）。交互、键盘、焦点和无障碍由 [Tab](Tab.md) 和 [栏](PrimaryTabRow.md) 管理。
