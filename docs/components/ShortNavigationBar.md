# ShortNavigationBar 短导航栏

[组件总览](../components.md) · [概览](https://m3.material.io/components/navigation-bar/overview) · [指南](https://m3.material.io/components/navigation-bar/guidelines) · [规格](https://m3.material.io/components/navigation-bar/specs) · [无障碍](https://m3.material.io/components/navigation-bar/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [QML 源码](../../src/components/ShortNavigationBar/ShortNavigationBar.qml)

在紧凑窗口中切换同一层级的目的地。推荐放置 3–5 个 [ShortNavigationBarItem](ShortNavigationBarItem.md)，避免把「新建」一类操作当成目的地。宽窗口可共用选择状态，改用 [WideNavigationRail](WideNavigationRail.md)。

![等宽排列、居中排列和无标签的短导航栏，左浅右深](../screenshots/ShortNavigationBar/Arrangements.png)

## 布局与 API

| 属性 | 类型及默认值 | 含义 |
| --- | --- | --- |
| `content` | 默认子项 | 直接放导航项，也可用 `Repeater`；只排布可见的短导航栏项。 |
| `containerColor` | `color`，`surfaceContainer` | 平面背景，无外投影。 |
| `contentColor` | `color`，`onSurfaceVariant` | 内容色参数。QML 不自动向子项提供 Compose 的局部颜色，项内图文由各自的 `colors` 决定。 |
| `windowInsets` | `rect`，四项均为 0 | `Qt.rect(左, 上, 右, 下)`，由宿主传入安全区。 |
| `arrangement` | `int`，`ShortNavigationBarArrangement.EqualWeight` | 等分或居中等分。 |

内容高 64 dp，隐式高度另加上、下安全区。横向空间由各项共享；选择状态不会改变项宽。布局镜像时反转排列与方向键。详见 [ShortNavigationBarDefaults](ShortNavigationBarDefaults.md) 和 [ShortNavigationBarArrangement](ShortNavigationBarArrangement.md)。

## 选择与键盘

外部维护当前目的地，`onClick` 请求切换，不自动改写 `selected` 或切换页面。左右键在可用项间循环移焦，跳过隐藏、禁用项；Enter 或空格激活。只显示图标时也应为每一项提供可读名称。选中指示器、状态层、涟漪和焦点环由导航项绘制。

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.ShortNavigationBar {
    id: bar
    width: 400
    property int current: 0
    Repeater {
        model: ["首页", "浏览", "收藏"]
        M.ShortNavigationBarItem {
            id: destination
            required property int index
            required property string modelData
            selected: bar.current === index
            onClick: () => bar.current = index
            icon: MaterialSymbol {
                text: ["home", "explore", "bookmark"][destination.index]
                fill: destination.selected ? 1 : 0
            }
            label: Text { text: destination.modelData }
        }
    }
}
```
