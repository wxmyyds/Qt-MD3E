# SecondaryTabRow 固定次选项卡栏

[组件总览](../components.md) · [概览](https://m3.material.io/components/tabs/overview) · [指南](https://m3.material.io/components/tabs/guidelines) · [规格](https://m3.material.io/components/tabs/specs) · [无障碍](https://m3.material.io/components/tabs/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [源码](../../src/components/SecondaryTabRow/SecondaryTabRow.qml)

用于主选项卡下方的内容分组，不替代顶层导航。所有项等宽，紧凑窗口建议不超过四项。选中内容为 onSurface，指示器为整项宽、2 dp 高的直角线。按 M3 次栏令牌取 2 dp，而非 Compose 1.5.0 默认指示器使用的 3 dp。

```qml
pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M

M.SecondaryTabRow {
    id: row
    width: 320
    selectedTabIndex: 0
    Repeater {
        model: ["概览", "日程", "地点"]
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
| `contentColor` | color，onSurface | 传递给选中项 |
| `indicator` | Component，secondaryIndicator | [TabRowDefaults](TabRowDefaults.md) 提供，null 隐藏 |
| `divider` | Component，底部 1 dp 分隔线 | 包含在栏高内，null 隐藏 |

宽度由宿主分配；若标签过多或标题较长，改用[滚动栏](SecondaryScrollableTabRow.md)。

栏高取各项所需高度的最大值，至少 48 dp。角色为 PageTabList；标签的输入、文字、禁用及无障碍见 [Tab](Tab.md)。指示器使用 primary，位置与宽度共用 DefaultSpatial 弹簧。
