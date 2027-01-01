# PrimaryScrollableTabRow 可滚动主选项卡栏

[组件总览](../components.md) · [概览](https://m3.material.io/components/tabs/overview) · [指南](https://m3.material.io/components/tabs/guidelines) · [规格](https://m3.material.io/components/tabs/specs) · [无障碍](https://m3.material.io/components/tabs/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [C++ 声明](../../src/components/PrimaryScrollableTabRow/PrimaryScrollableTabRow.h) · [共享实现](../../src/components/PrimaryTabRow/TabStrip.cpp)

![可滚动主栏与次栏，分别停在首项和末项](../screenshots/Tabs/Scrollable.png)

用于主内容区域的同级分类，通常放在应用栏下方。根据内容宽度横向滚动。内容默认使用 primary，指示器高 3 dp，与内容等宽（至少 24 dp，不超过项宽），上圆角 3 dp、下直角。

```qml
pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M

M.PrimaryScrollableTabRow {
    id: row
    width: 320
    selectedTabIndex: 0
    Repeater {
        model: ["音乐现场", "艺术展览", "电影放映", "手作工坊", "自然观察"]
        delegate: M.Tab {
            id: entry
            required property int index
            required property string modelData
            selected: row.selectedTabIndex === index
            onClick: () => row.selectedTabIndex = index
            text: Text { text: entry.modelData }
        }
    }
}
```

## 接口与布局

对应 Compose Material 3 1.5.0。公共行为见 [PrimaryTabRow](PrimaryTabRow.md)。

| 属性 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `selectedTabIndex` | int，必填 | 从 0 开始，越界或空栏不显示指示器 |
| `tabs` | 默认子项插槽 | 声明 [Tab](Tab.md) 或 [LeadingIconTab](LeadingIconTab.md)，支持 Repeater |
| `containerColor` | color，surface | 容器背景，直角，无投影 |
| `contentColor` | color，primary | 默认用于选中项和未选项，可在项上分别覆盖 |
| `indicator` | Component，primaryIndicator | [TabRowDefaults](TabRowDefaults.md) 提供，null 隐藏 |
| `divider` | Component，底部 1 dp 分隔线 | 包含在栏高内，null 隐藏 |
| `scrollState` | QtObject，每栏独立 | 可传入带可写实数 value 的状态对象，单位为从起始侧起算的 dp |
| `edgePadding` | real，52 | 首尾留白，单位 dp |
| `minTabWidth` | real，90 | 单项最小宽度，单位 dp |

默认 `scrollState` 还提供只读 `maxValue` 和 `isScrollInProgress`。模型尚未加载时保留外部传入的滚动位置，布局就绪后再恢复。支持触摸和鼠标横拖，滚动不激活标签。选中项尽量居中，移焦只滚动到目标可见；不做无限循环。

栏高取各项所需高度的最大值，至少 48 dp。角色为 PageTabList；标签的输入、文字、禁用及无障碍见 [Tab](Tab.md)。指示器使用 primary，位置与宽度及自动滚动共用主题 DefaultSpatial 曲线。
