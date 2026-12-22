# NavigationBar 导航栏

[组件总览](../components.md) · [导航项文档](NavigationBarItem.md) · [源码](../../src/components/NavigationBar/NavigationBar.qml) · [主题令牌](../../src/theme/Appearance.qml) · [Gallery 示例](../../tools/gallery/NavigationBarExample.qml)

官方依据（M3 Expressive）：[概览](https://m3.material.io/components/navigation-bar/overview) · [使用指南](https://m3.material.io/components/navigation-bar/guidelines) · [规格与令牌](https://m3.material.io/components/navigation-bar/specs) · [无障碍](https://m3.material.io/components/navigation-bar/accessibility)

`M.NavigationBar` 实现 M3 Expressive 推荐的弹性导航栏（Flexible navigation bar），固定在紧凑或中等窗口底部，用于在 3–5 个（中等窗口水平布局最多 6 个）同等重要的顶层目的地之间切换。既支持通过 `items` 数组数据驱动，也支持嵌套 [M.NavigationBarItem](NavigationBarItem.md) 子组件声明。

## 示例

```qml
import QtQuick
import QtQuick.Layouts
import MD3E.Components as M

ColumnLayout {
    width: 412
    spacing: 16

    M.NavigationBar {
        Layout.fillWidth: true
        items: [
            { text: "首页", iconName: "home", accessibleText: "音乐首页" },
            { text: "浏览", iconName: "explore", badge: true },
            { text: "电台", iconName: "radio" },
            { text: "资料库", iconName: "library_music", badge: 3 }
        ]
    }

    M.NavigationBar {
        Layout.fillWidth: true
        itemOrientation: "horizontal"
        currentIndex: 1
        M.NavigationBarItem { text: "收件箱"; iconName: "mail"; badge: 8 }
        M.NavigationBarItem { text: "聊天"; iconName: "chat"; badge: true }
        M.NavigationBarItem { text: "空间"; iconName: "groups" }
        M.NavigationBarItem { text: "会议"; iconName: "videocam" }
    }
}
```

## 公开接口

| 属性 / 信号 | 默认值与行为 |
| --- | --- |
| `itemOrientation: string` | 默认 `"vertical"`（图标在上、标签在胶囊下方，适合紧凑窗口），可选 `"horizontal"`（图标与标签并排在胶囊内，适合中等窗口）。 |
| `arrangement: string` | 默认 `"auto"`（垂直自动映射 `"equalWeight"` 等宽平分，水平自动映射 `"centered"` 居中聚合），也可显式指定 `"equalWeight"` 或 `"centered"`。 |
| `items: var` | 默认 `null`。提供对象数组 `{ text, iconName, badge?, enabled?, accessibleText? }` 时自动实例化导航项；不可与子组件 `NavigationBarItem` 同时混用。 |
| `currentIndex: int` | 默认 `0`（若子组件预先设置 `checked: true` 则初始对齐该项），始终保持唯一有效目的地处于选中状态。 |
| `textScale: real` | 默认 `1.0`。字号放大到 `1.5`、`2.0` 时按可用宽度换行，容器随最高项增高，不限制为两行。 |
| `mirrored: bool` | 默认跟随 `LayoutMirroring.enabled` 或应用全局从右向左（RTL）方向。 |
| `containerColor`、`activeIndicatorColor` | 默认映射 `Theme.colors.surfaceContainer` 与 `Theme.colors.secondaryContainer`。 |
| `activeIconColor`、`activeLabelColor` | 默认映射 `Theme.colors.onSecondaryContainer` 与 `Theme.colors.secondary`。 |
| `inactiveIconColor`、`inactiveLabelColor` | 默认均映射 `Theme.colors.onSurfaceVariant`。 |
| `stateLayerColor`、`focusIndicatorColor` | 默认映射 `Theme.colors.onSecondaryContainer` 与 `Theme.colors.secondary`。 |
| `count`、`navItems`、`valid` | 只读。分别返回当前导航项数量、实例数组及配置合法状态（垂直 3–5 项、水平 3–6 项）。 |
| `activated(int index)` | 切换到新目的地时触发。 |
| `reselected(int index)` | 再次激活当前已选中的目的地时触发（供业务页面将滚动位置复位至顶部，不会取消当前选中态）。 |

## 尺寸、布局与配色

- **容器与无阴影**：默认最小高度 64 dp、直角矩形（`CornerNone`），填充 `surfaceContainer` 与页面正文区分；官方规格虽标记容器相对层级 `level2`，但明确规定 **不绘制投影阴影（No shadow）**。
- **垂直导航项（Vertical）**：默认等宽平分容器宽度；活动指示器胶囊为 56×32 dp 全圆角（`CornerFull`），上下外边距 6 dp，胶囊与底部标签间距 4 dp。
- **水平导航项（Horizontal）**：默认胶囊高 40 dp，上下各留 12 dp，前后内边距各 16 dp，图文间隔 4 dp。`centered` 按最宽项的加粗标签、图标和内边距计算统一槽宽，切换选中项时不移动相邻项；空间充足时窗口变宽只增加两侧留白。
- **排版与图标**：标签使用 `Typography.labelMedium`（12 sp / 16 sp 行高，按导航项令牌使用 0 字距），未选中为 Medium（500）字重，选中切换为 Bold（700）字重；图标固定 24 dp，未选中为空心描边（`fill: 0`），选中切换为实心填充（`fill: 1`）。
- **徽标（Badge）**：复用 [M.Badge](Badge.md) 锚定在 24 dp 图标右上角（RTL 自动镜像至左上角），在垂直与水平布局下位置一致。水平布局会为超出 4 dp 间隔的多位徽标额外预留空间，防止遮住标签。`badge: true` 显示 6 dp 小圆点，正整数或短文本显示 16 dp 大徽标（超过 999 显示 `999+`），`null` / `false` / `0` 隐藏。

## 状态、动效与无障碍

- **状态与焦点分离**：状态层、有界涟漪与 3 dp 键盘焦点环均约束在胶囊指示器边界上（悬停 8%、聚焦 10%、按下 10% `onSecondaryContainer`）。鼠标或触控点击保持 `Qt.MouseFocusReason`，仅键盘聚焦时显示外扩焦点环。
- **选中与取消选中**：指示器从图标中心沿水平方向展开并轻微回弹，高度不变。水平项的起点不是整个胶囊的中心，RTL 时跟随图标镜像。旧胶囊同步收起、淡出，图标由填充变回轮廓。初始选中直接呈现最终状态；重复点击不重播选中动画。
- **动效令牌**：官网规定了展开方向和图标填充行为，`md.comp.nav-bar` 令牌表没有为切换单列时长。项目用 `Appearance.navigationBar.indicatorMotion`（默认 `fastSpatial`，350 ms）控制宽度，用 `effectsMotion`（默认 `fastEffects`，150 ms）控制透明度、图标填充和颜色。时长来自项目主题，不是从示例视频估算的固定值。
- **键盘与读屏语义**：容器暴露 `Accessible.PageTabList`，子项暴露 `Accessible.PageTab`；支持 `Tab` 进出各导航项，也支持左右/上下方向键、`Home`/`End` 循环跳过禁用项移动焦点，按 `Space` 或 `Enter` 激活。可通过 `accessibleText` 为简短 UI 标签补充更完整的读屏说明（如标签显示“资料库”，无障碍名称设为“音乐资料库”）。

## 已确认的规范差异与已知限制

1. 仅实现当前官方推荐的 M3 Expressive Flexible navigation bar（64 dp），不提供官方已标注“Not recommended”的 80 dp Baseline 旧版及 3D 空间专属的 XR Orbiter。
2. 选中项标签文字颜色在垂直与水平布局下统一遵循官方 M3 Expressive 规范与令牌表的 `secondary`，同时支持按需覆盖 `activeLabelColor`。
3. 官网通常建议 3–5 个目的地。项目在中等窗口的水平布局允许第 6 项，属于布局扩展，不是官网统一要求。
4. 水平胶囊测量图尾部标为 20 dp，`md.comp.nav-bar.item.horizontal.active-indicator.trailing-space` 为 16 dp。按已确认的令牌优先原则，前后都使用 16 dp。
5. 宿主需为每项提供至少 48 dp 触控宽度，并为图标、徽标和标签留出足够空间；宽度不足时应改用垂直项。字号放大时请保留导航栏隐式高度。
6. 页面滚动联动隐藏导航栏及顶层转场动画属于宿主页面容器职责，不在导航栏组件内部耦合页面滚动视图；尚未使用真实读屏软件验证播报。

## Gallery 预览

Gallery 的「导航栏」页提供完整页面视口与底部导航栏联动演示（含切换时淡出旧页面并从顶部淡入新页面、重复点击已选项平滑滚回顶部、右对齐前置 FAB 搭配），支持在右侧属性面板实时切换垂直/水平导航项、自动/等宽/居中排布、3–6 个目的地数量、100%/150%/200% 文本缩放、圆点与数字徽标、禁用单项及 RTL 布局，并同时展示 `M.NavigationBarItem` 子组件声明示例。预览区不足时整体缩放模拟窗口，不改变组件令牌。
