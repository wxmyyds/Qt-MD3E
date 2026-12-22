# NavigationBarItem 导航栏项

[组件总览](../components.md) · [导航栏文档](NavigationBar.md) · [源码](../../src/components/NavigationBarItem/NavigationBarItem.qml) · [主题令牌](../../src/theme/Appearance.qml)

官方依据（M3 Expressive）：[概览](https://m3.material.io/components/navigation-bar/overview) · [使用指南](https://m3.material.io/components/navigation-bar/guidelines) · [规格与令牌](https://m3.material.io/components/navigation-bar/specs) · [无障碍](https://m3.material.io/components/navigation-bar/accessibility)

`M.NavigationBarItem` 表示 [M.NavigationBar](NavigationBar.md) 中的单个顶层目的地，承载 24 dp 图标、简短文字标签、活动指示器胶囊及可选的右上角徽标。

## 示例

```qml
import QtQuick
import MD3E.Components as M

M.NavigationBar {
    width: 380
    M.NavigationBarItem { text: "首页"; iconName: "home" }
    M.NavigationBarItem { text: "出行"; iconName: "commute"; badge: true }
    M.NavigationBarItem { text: "已保存"; iconName: "bookmark"; badge: 3; checked: true }
    M.NavigationBarItem { text: "个人"; iconName: "person" }
}
```

## 公开接口

| 属性 | 默认值与行为 |
| --- | --- |
| `text: string` | 必填单行非空目的地标签文字（建议 1–2 个词）。 |
| `iconName: string` | 必填 Material Symbols 图标名；未选中时渲染轮廓态（`fill: 0`），选中时渲染填充态（`fill: 1`）。 |
| `badge: var` | 默认 `null`（隐藏）。设为 `true` 显示 6 dp 小圆点徽标；设为正整数或不超过 4 个字符的短文本显示 16 dp 大徽标；设为 `false` 或 `0` 隐藏。 |
| `accessibleText: string` | 默认 `""`。非空时替代 `text` 作为无障碍主名称（有激活徽标时自动附加徽标信息），适合为简短可见标签提供更明确的语义说明。 |
| `checked: bool` / `selected: bool` | 是否为当前活动目的地；位于 `NavigationBar` 内时与父栏 `currentIndex` 双向同步，重复点击已选项保持选中并触发父栏 `reselected`。 |
| `enabled: bool` | 默认 `true`。禁用时图标与标签以 38% 不透明度显示，不响应点击、悬停和键盘聚焦。 |
| `itemOrientation: string` | 默认继承所属 `NavigationBar.itemOrientation`（独立使用时默认 `"vertical"`），可选 `"horizontal"`。 |
| `textScale: real` | 默认继承所属 `NavigationBar.textScale`（`1.0`）；大于 `1.0` 时允许标签换两行。 |
| `indicatorColor`、`activeIconColor`、`activeLabelColor`、`inactiveIconColor`、`inactiveLabelColor`、`stateLayerColor`、`focusIndicatorColor` | 默认继承所属 `NavigationBar`（或 `Appearance.navigationBar`）的对应颜色角色，支持按单项覆盖。 |
| `valid: bool` | 只读。检查方向、标签、图标名、徽标值与文本缩放比例是否合法。 |

## 交互与无障碍

- 整个导航项槽位（保证不小于 48×48 dp 触控目标）均可点击，而视觉状态层、涟漪与 3 dp 键盘焦点环精确收敛在活动指示器胶囊区域内。
- 暴露 `Accessible.PageTab` 角色与 `Accessible.checked` 状态；关于容器布局、动效与规范取舍详见 [NavigationBar 文档](NavigationBar.md)。
