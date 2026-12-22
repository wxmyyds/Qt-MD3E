# NavigationRailItem 导航轨项

[组件总览](../components.md) · [导航轨](NavigationRail.md) · [源码](../../src/components/NavigationRailItem/NavigationRailItem.qml) · [主题令牌](../../src/theme/Appearance.qml)

官方依据（M3 Expressive）：[概览](https://m3.material.io/components/navigation-rail/overview) · [使用指南](https://m3.material.io/components/navigation-rail/guidelines) · [规格与令牌](https://m3.material.io/components/navigation-rail/specs) · [无障碍](https://m3.material.io/components/navigation-rail/accessibility)

每个 `M.NavigationRailItem` 表示一个目的地，直接声明在 [M.NavigationRail](NavigationRail.md) 内。收起和展开使用同一实例，主项不会随展开重新编号。

## 示例

```qml
import QtQuick
import MD3E.Components as M

M.NavigationRail {
    height: 560
    M.NavigationRailItem { text: "首页"; iconName: "home" }
    M.NavigationRailItem { text: "消息"; iconName: "mail"; badge: 8; checked: true }
    M.NavigationRailItem { text: "收藏"; iconName: "star"; badge: true }
    M.NavigationRailItem { text: "最近"; iconName: "history"; expandedOnly: true; section: "更多" }
}
```

## 公开接口

| 属性 | 行为 |
| --- | --- |
| `text`、`iconName` | 必填非空单行标签与 Material Symbols 图标名。用简短、明确的目的地名，避免靠缩小字号容纳长句。 |
| `checked`、`selected` | 预选或设置 `checked` 与父轨索引同步；`selected` 只读。重复激活不取消当前选择。 |
| `expandedOnly`、`section` | 前者默认关闭，开启后只在展开时出现；后者默认空，非空时在展开项上方显示分组标题，标题不参与选择。 |
| `badge` | 默认无。设为 `true` 显示圆点，正整数或最多 4 个字符的短文本显示大徽标，超过 999 显示 `999+`。收起时锚定图标，展开时放在标签尾侧，RTL 镜像。 |
| `enabled`、`accessibleText` | 默认启用。禁用项不响应输入，图标和文字用 38% 不透明度。无障碍名称默认使用标签，可用更完整的说明替换，并附加徽标信息。 |
| 样式 | 继承父轨的 `textScale`、`activeIconColor`、`activeLabelColor`、`inactiveIconColor`、`inactiveLabelColor`、`stateLayerColor`、`focusIndicatorColor`；单项 `indicatorColor` 对应父轨 `activeIndicatorColor`。 |

## 视觉、交互与无障碍

- 收起时 24 dp 图标居于 56×32 dp 全圆角胶囊，标签间距 4 dp，使用 Label Medium（12/16 sp）。展开时胶囊默认包裹内容，高 56 dp，前后内边距 16 dp，图文间隔 8 dp，使用 Label Large（14/20 sp）。放大文字时高度随内容增加。
- 选中胶囊为 `secondaryContainer`，图标为 `onSecondaryContainer`。官网配色图将水平选中标签标作 `onSecondaryContainer`；按已确认的令牌优先原则，两种方向均采用 `md.comp.nav-rail.item.active.label-text.color` 对应的 `secondary`。未选中图文为 `onSurfaceVariant`。
- 状态层为 `onSecondaryContainer`，悬停 8%、键盘聚焦 10%、按下使用有界涟漪。焦点环宽 3 dp、外间距 2 dp。胶囊从图标中心单轴展开并轻微回弹，图标同步填充；取消时收起淡出。无额外阴影。
- 整行都是触控目标；Tab 或方向键聚焦，Space 或 Enter 激活。读屏角色为 `Accessible.PageTab`，暴露选中状态。图标依赖系统字体，尚未实测真实读屏软件。Gallery 与模态行为见[导航轨文档](NavigationRail.md)。
