# NavigationRail 导航轨

[组件总览](../components.md) · [导航轨项](NavigationRailItem.md) · [源码](../../src/components/NavigationRail/NavigationRail.qml) · [主题令牌](../../src/theme/Appearance.qml) · [Gallery 示例](../../tools/gallery/NavigationRailExample.qml)

官方依据（M3 Expressive）：[概览](https://m3.material.io/components/navigation-rail/overview) · [使用指南](https://m3.material.io/components/navigation-rail/guidelines) · [规格与令牌](https://m3.material.io/components/navigation-rail/specs) · [无障碍](https://m3.material.io/components/navigation-rail/accessibility)

`M.NavigationRail` 在窗口起始侧切换顶层目的地。中等及更宽窗口适合常驻导航轨；紧凑窗口通常使用 [NavigationBar](NavigationBar.md)，需要更多目的地时也可从外部菜单打开模态展开轨。不要在同一窗口同时显示两套主导航。

## 示例

```qml
import QtQuick
import MD3E.Components as M

Item {
    width: 800
    height: 600
    M.NavigationRail {
        id: rail
        height: parent.height
        x: mirrored ? parent.width - width : 0
        items: [
            { text: "首页", iconName: "home" },
            { text: "收件箱", iconName: "mail", badge: 6 },
            { text: "收藏", iconName: "bookmark" },
            { text: "归档", iconName: "archive", expandedOnly: true, section: "更多" }
        ]
        onActivated: index => console.log("打开", items[index].text)
    }
    Text {
        x: rail.mirrored ? 0 : rail.width
        width: parent.width - rail.width
        text: rail.items[rail.currentIndex].text
    }
}
```

宿主把导航轨放在正文滚动容器外，保留隐式宽度，并在 RTL 时放在右侧。标准展开会改变布局占宽；模态展开通过窗口 Overlay 覆盖正文，不改变宿主为收起态预留的宽度。

## 公开接口

| 属性、方法或信号 | 默认值与行为 |
| --- | --- |
| `items` | 默认 `null`。使用对象数组或直接声明 [NavigationRailItem](NavigationRailItem.md)，不可混用。字段为 `text`、`iconName`，可选 `enabled`、`badge`、`accessibleText`、`expandedOnly`、`section`。 |
| `currentIndex` | 默认 0，按完整列表编号。允许声明式预选；折叠时保留已选次级项及其页面，不切换到其他主项。 |
| `count`、`primaryCount`、`navItems`、`valid` | 总数、常驻目的地数量、实际实例及配置合法性。要求 3–7 个主目的地，可追加仅展开可见的次级项。非法配置不显示。 |
| `expanded`、`open()`、`close()` | 默认收起。展开、收起或由顶部菜单切换。 |
| `modal`、`hideOnCollapse` | 均默认关闭。前者选择模态展开；后者使收起时占宽为零，宿主必须提供外部入口。 |
| `narrow`、`expandedWidth` | 默认收起宽 96 dp，窄版 80 dp。展开宽度在 220–360 dp 内，项目默认 256 dp。 |
| `showMenu`、`centered` | 默认显示菜单，目的地靠上排列。可改为整组垂直居中；菜单与 FAB 始终靠上。隐藏菜单时由宿主控制开合。 |
| `fabIconName`、`fabText`、`fabClicked()` | 同时提供图标名与简短文字才显示顶部主操作，激活时发出信号，不占目的地索引。 |
| `dividerVisible`、`fullWidthIndicator` | 默认关闭。分别在正文侧显示竖分隔线、让展开指示器填满两侧各留 16 dp 后的宽度。 |
| `mirrored`、`textScale` | 跟随布局镜像或应用方向；默认字号比例 1，正数有效。放大到 2 倍时允许换行、增高，空间不足可在轨内滚动。 |
| `activated(index)`、`reselected(index)` | 用户选择新项或再次激活当前项。模态下两者均关闭导航轨；页面切换、回顶由宿主处理。 |
| 颜色覆盖 | `containerColor`、`modalColor`、`scrimColor`、`activeIndicatorColor`、`activeIconColor`、`activeLabelColor`、`inactiveIconColor`、`inactiveLabelColor`、`stateLayerColor`、`focusIndicatorColor` 默认来自 `Appearance.navigationRail`。 |

## 布局、状态与动效

- 标准容器为直角 `surface`，可覆盖为透明色，需保证内容对比度。模态容器用 `surfaceContainer`、外侧 16 dp 圆角和 32% `scrim` 遮罩。模态标高令牌为 level 2，按已确认方案不额外绘制投影。
- 顶部留 44 dp。菜单和 [扩展 FAB](ExtendedFloatingActionButton.md) 与轨一起切换，头部和目的地组之间至少 40 dp。内嵌 FAB 静止标高遵循指南的 level 0，项目在交互时也不添加投影，保留状态层、焦点环与有界涟漪。独立 FAB 不变。
- 收起时每项最小高 64 dp，项间 4 dp，图标胶囊上方和标签下方各留 6 dp；展开时最小高 56 dp，无项间距。整行都可点击。选中项胶囊从图标中心水平展开，图标填充，未选中图标为轮廓。详见[导航轨项](NavigationRailItem.md)。
- 宽度和布局过渡复用项目 `expressiveDefaultSpatial`；选中宽度和透明度分别使用 `fastSpatial`、`fastEffects`。它们是项目对官方行为的实现选择，并非导航轨专属时长令牌。无需启用可选动画模块。

## 键盘、无障碍和限制

首个交互目标依次为菜单、FAB 或第一项。Tab 和方向键移动焦点，跳过禁用和收起时不可见的项；空格或 Enter 激活。模态中 Tab 循环，点击遮罩、Esc 或返回键可关闭，入口仍可用时恢复焦点。容器使用 `Accessible.PageTabList`，导航项使用 `Accessible.PageTab`。未使用真实读屏软件核验播报。

当前只提供 Expressive 收起与展开形态，不包含旧版、XR Orbiter 或 Android 系统预测返回手势。断点选择、页面路由和系统安全区由应用负责。较长的 FAB 文本需要宿主为展开态预留足够宽度。

## Gallery

「Navigation rail 导航轨」页可切换标准与模态、隐藏、窄版、居中、全宽胶囊、分隔线、菜单、FAB、次级项、徽标、字号及 RTL。示例用数组和子项两种方式展示页面切换、回顶与新建歌单；窗口级遮罩覆盖整个 Gallery。
