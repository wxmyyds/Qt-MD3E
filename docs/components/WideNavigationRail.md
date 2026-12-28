# WideNavigationRail 常驻宽导航轨

[组件总览](../components.md) · [概览](https://m3.material.io/components/navigation-rail/overview) · [指南](https://m3.material.io/components/navigation-rail/guidelines) · [规格](https://m3.material.io/components/navigation-rail/specs) · [无障碍](https://m3.material.io/components/navigation-rail/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [QML 源码](../../src/components/WideNavigationRail/WideNavigationRail.qml)

用于中、大窗口的一级目的地导航。折叠与展开均占据布局宽度，不遮挡内容。需要临时覆盖内容时使用 [ModalWideNavigationRail](ModalWideNavigationRail.md)。

![同一收件箱的折叠和展开导航轨，左浅右深](../screenshots/WideNavigationRail/Inline.png)

## API 与布局

| 属性 | 类型及默认值 | 作用 |
| --- | --- | --- |
| `state` | [WideNavigationRailState](WideNavigationRailState.md)，默认折叠 | QML 状态对象；不是 `Item.state` 字符串。 |
| `shape` | `var`，0 | 圆角半径，或按 `topStart/topEnd/bottomStart/bottomEnd` 指定。 |
| `colors` | [WideNavigationRailColors](WideNavigationRailColors.md)，由 [WideNavigationRailDefaults.colors()](WideNavigationRailDefaults.md) 创建 | 默认 `surface`，无外投影。 |
| `header` | `Component`，`null` | 可选菜单按钮或操作槽，在目的地上方固定，与列表间隔 40 dp。 |
| `windowInsets` | `rect`，全 0 | 宿主传入安全区；垂直布局读取上、下分量。 |
| `contentPadding` | `var`，顶部 44 dp，余为 0 | 当前布局使用 `top`、`bottom`。 |
| `arrangement` | `int`，`Qt.AlignTop` | 内容较短时还可选 `Qt.AlignVCenter` 或 `Qt.AlignBottom`。 |
| `content` | 默认子项 | 直接放置 [WideNavigationRailItem](WideNavigationRailItem.md)。 |

折叠宽 96 dp，项间隔 4 dp；展开按内容取 220–360 dp，项间隔为 0。用 `state.toggle()` 切换，导航轨按 `Appearance.defaultSpatial` 动画改变宽度。内容超过可用高度时列表可滚动。上下键循环移焦并跳过禁用项，空格或 Enter 激活。页面与选中项由宿主同步，焦点移动不自动切换目的地。

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.WideNavigationRail {
    id: rail
    height: 480
    property int current: 0
    header: M.IconButton {
        Accessible.name: "切换导航轨"
        onClick: () => rail.state.toggle()
        MaterialSymbol { text: "menu" }
    }
    Repeater {
        model: ["收件箱", "已发送", "草稿"]
        M.WideNavigationRailItem {
            id: entry
            required property int index
            required property string modelData
            railExpanded: rail.state.targetValue === M.WideNavigationRailValue.Expanded
            selected: rail.current === index
            onClick: () => rail.current = index
            icon: MaterialSymbol { text: ["inbox", "send", "drafts"][entry.index] }
            label: Text { text: entry.modelData }
        }
    }
}
```
