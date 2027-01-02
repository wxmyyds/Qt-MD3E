# LeadingIconTab 前置图标选项卡

[组件总览](../components.md) · [概览](https://m3.material.io/components/tabs/overview) · [指南](https://m3.material.io/components/tabs/guidelines) · [规格](https://m3.material.io/components/tabs/specs) · [无障碍](https://m3.material.io/components/tabs/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [C++ 声明](../../src/components/LeadingIconTab/LeadingIconTab.h) · [共享实现](../../src/components/Tab/TabButton.cpp)

![固定栏：上下图文、纯文字、纯图标、自定义徽标内容、次栏前置图标](../screenshots/Tabs/Fixed.png)

与 [Tab](Tab.md) 共用选中、点击、禁用、颜色、状态层、键盘和无障碍行为。对应 Compose Material 3 1.5.0 的行内变体：`text`、`icon` 均为必填 Component，没有 content 插槽；`selected` 和 `onClick` 也必填。保留 enabled、selectedContentColor、unselectedContentColor、interactionSource，默认值见 Tab。

最小高度 48 dp。24 dp 图标排在 titleSmall 文字的起始侧，间隔 8 dp，RTL 时移到右侧。长标题宜使用 [可滚动主栏](PrimaryScrollableTabRow.md)。

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.SecondaryTabRow {
    id: row
    width: 320
    selectedTabIndex: 0
    M.LeadingIconTab {
        selected: row.selectedTabIndex === 0
        onClick: () => row.selectedTabIndex = 0
        icon: MaterialSymbol { text: "today" }
        text: Text { text: "今天" }
    }
    M.LeadingIconTab {
        selected: row.selectedTabIndex === 1
        onClick: () => row.selectedTabIndex = 1
        icon: MaterialSymbol { text: "event" }
        text: Text { text: "明天" }
    }
}
```
