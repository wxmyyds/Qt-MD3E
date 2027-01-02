# PrimaryTabRow 固定主选项卡栏

[组件总览](../components.md) · [概览](https://m3.material.io/components/tabs/overview) · [指南](https://m3.material.io/components/tabs/guidelines) · [规格](https://m3.material.io/components/tabs/specs) · [无障碍](https://m3.material.io/components/tabs/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [C++ 声明](../../src/components/PrimaryTabRow/PrimaryTabRow.h) · [共享实现](../../src/components/PrimaryTabRow/TabStrip.cpp)

![固定栏：上下图文、纯文字、纯图标、自定义徽标内容、次栏前置图标](../screenshots/Tabs/Fixed.png)

用于主内容区域的同级分类，通常放在应用栏下方。所有项等宽，紧凑窗口建议不超过四项。内容默认使用 primary，指示器高 3 dp，与内容等宽（至少 24 dp，不超过项宽），上圆角 3 dp、下直角。

```qml
pragma ComponentBehavior: Bound
import QtQuick
import MD3E.Components as M

M.PrimaryTabRow {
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

对应 Compose Material 3 1.5.0。

| 属性 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `selectedTabIndex` | int，必填 | 从 0 开始，越界或空栏不显示指示器 |
| `tabs` | 默认子项插槽 | 声明 [Tab](Tab.md) 或 [LeadingIconTab](LeadingIconTab.md)，支持 Repeater |
| `containerColor` | color，surface | 容器背景，直角，无投影 |
| `contentColor` | color，primary | 默认用于选中项和未选项，可在项上分别覆盖 |
| `indicator` | Component，primaryIndicator | [TabRowDefaults](TabRowDefaults.md) 提供，null 隐藏 |
| `divider` | Component，底部 1 dp 分隔线 | 包含在栏高内，null 隐藏 |

宽度由宿主分配；若标签过多或标题较长，改用[滚动栏](PrimaryScrollableTabRow.md)。

栏高取各项所需高度的最大值，至少 48 dp。角色为 PageTabList；标签的输入、文字、禁用及无障碍见 [Tab](Tab.md)。指示器使用 primary，位置与宽度共用主题 DefaultSpatial 曲线。

## 与内容联动

栏只绘制标签和指示器。将 `selectedTabIndex`、各项 `selected` 和下方内容绑定到同一个外部索引，在 `onClick` 中决定是否更新。未接受请求前不切换。Qt 的宽度、布局和镜像用原生属性与 LayoutMirroring 表达，不提供额外页面容器。

底部分隔线使用 [HorizontalDivider](HorizontalDivider.md)，默认取 `outlineVariant`，与 Compose 默认值一致。自定义 `indicator` 的定位方式见 [TabRowDefaults](TabRowDefaults.md)。
