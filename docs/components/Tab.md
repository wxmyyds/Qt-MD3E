# Tab 选项卡

[组件总览](../components.md) · [概览](https://m3.material.io/components/tabs/overview) · [指南](https://m3.material.io/components/tabs/guidelines) · [规格](https://m3.material.io/components/tabs/specs) · [无障碍](https://m3.material.io/components/tabs/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [C++ 声明](../../src/components/Tab/Tab.h) · [共享实现](../../src/components/Tab/TabButton.cpp)

![固定栏：上下图文、纯文字、纯图标、自定义徽标内容、次栏前置图标](../screenshots/Tabs/Fixed.png)

用于切换同一层级的相关内容，不用于必须依次完成的步骤。通常置于 [PrimaryTabRow](PrimaryTabRow.md) 或其他选项卡栏中。同一栏内应统一图文排列方式。

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.PrimaryTabRow {
    id: row
    width: 320
    selectedTabIndex: 0
    M.Tab {
        selected: row.selectedTabIndex === 0
        onClick: () => row.selectedTabIndex = 0
        text: Text { text: "出行" }
        icon: MaterialSymbol { text: "flight" }
    }
    M.Tab {
        selected: row.selectedTabIndex === 1
        onClick: () => row.selectedTabIndex = 1
        text: Text { text: "收藏" }
        icon: MaterialSymbol { text: "bookmark" }
    }
}
```

## 接口与内容

| 属性 | 类型与默认值 | 说明 |
| --- | --- | --- |
| `selected` | bool，必填 | 由宿主与栏的索引绑定到同一份状态 |
| `onClick` | 无参函数，必填 | 点击或键盘激活时调用，重复激活也通知；不自行修改选中状态 |
| `enabled` | bool，true | 禁用后跳过键盘导航，不触发点击 |
| `text`、`icon` | Component，null | 文字、图标可单独使用，同时提供时图标在上 |
| `content` | Component，null | 对应 Compose 1.5.0 自定义内容重载，替代标准图文；用一个有隐式尺寸的根项，多个子项可用 Column 包裹 |
| `selectedContentColor` | color，继承栏的 contentColor | 独立使用时取主栏选中色 |
| `unselectedContentColor` | color，默认与 selectedContentColor 相同 | 可单独覆盖，悬停或聚焦不强制改写前景色 |
| `interactionSource` | QtObject，null | 可提供带可写 bool 属性 hovered、focused、pressed 的对象接收状态 |

标准文字使用 Text，自动应用 titleSmall（14/20）、居中、至多两行，溢出省略。图标 24 dp，自动设置根项支持的 iconSize 和 color；[Badge](Badge.md) 可在插槽中组合，由宿主更新数字或隐藏。行内图标见 [LeadingIconTab](LeadingIconTab.md)。自定义 `content` 保留自身颜色绑定，可从 `parent.contentColor` 读取当前色。图标单独使用或文字语义不明时，必须设置 Accessible.name；重要徽标信息可写入 Accessible.description。

## 状态与交互

- 常规最小高度 48 dp，上下图文 72 dp，图标与文字相隔 4 dp，左右各留 16 dp。上下布局按 Compose 1.5.0 取 72 dp，与 M3 规格图的 64 dp 不同。固定栏应给每项至少 48 dp 宽，空间不足时改用滚动栏。
- 主栏选中为 primary，次栏为 onSurface。默认未选与选中同色，通过指示器区分当前项。禁用内容为 onSurface 38%。选入与退出分别使用 DefaultEffects 200 ms 和 FastEffects 150 ms。
- 悬停、键盘聚焦显示状态层，按压显示有界涟漪。键盘焦点使用 secondary 内环，内缩 3 dp、线宽 3 dp、圆角 12 dp。鼠标和触摸不显示键盘环。
- Qt 无障碍角色为 PageTab，暴露名称和选中状态。Tab、Shift+Tab、左右方向键移焦，Home/End 到首末可用项，左右键按 RTL 镜像，不循环。Space 或 Enter 激活；单纯移焦不切页。内容页、手势翻页和导航状态由宿主管理。
