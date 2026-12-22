# FloatingActionButton 悬浮操作按钮

[返回组件总览](../components.md) · [FloatingActionButton.qml](../../src/components/FloatingActionButton/FloatingActionButton.qml)

悬浮操作按钮（FAB）突出当前屏幕最重要的正向操作，例如创建或开始流程。每个屏幕建议最多显示一个。需要可见标签时用 [ExtendedFloatingActionButton](ExtendedFloatingActionButton.md)。

官方依据（Material Design 3 Expressive）：[概览](https://m3.material.io/components/floating-action-button/overview) · [使用指南](https://m3.material.io/components/floating-action-button/guidelines) · [规格与令牌](https://m3.material.io/components/floating-action-button/specs) · [无障碍](https://m3.material.io/components/floating-action-button/accessibility)

## 用法

```qml
import MD3E.Components as M

M.FloatingActionButton {
    text: "创建消息"
    iconName: "add"
    size: "medium"
    variant: "primaryContainer"
    onClicked: console.log("创建消息")
}
```

宿主应将按钮放在滚动区域外，预留边距和焦点环空间。紧凑窗口通常放在底部尾侧，宽窗口可放在导航区域附近；组件不处理响应式定位或遮挡。

## 公开接口

基于 Qt 6.8+ 的 `QtQuick.Templates.AbstractButton`。通过 `clicked()` 处理主操作，不用于切换选择。

| 属性 | 默认值 | 行为 |
| --- | --- | --- |
| `text` | 必填 | 描述动作的名称，用作无障碍名称和 Tooltip 文本。要求单行非空文字。 |
| `iconName` | 必填 | Material Symbols Rounded 图标名。图标使用填充样式，装饰图标不重复朗读。 |
| `size` | `medium` | `fab`、`medium` 或 `large`。Small FAB 在 Expressive 中不推荐，因此不提供。 |
| `variant` | `primaryContainer` | 六种容器 / 内容配色，见下表。 |
| `iconSize` | 按尺寸令牌 | 正数可覆盖图标大小，不改变容器尺寸。 |
| `containerColor`、`contentColor` | 随 `variant` 和主题 | 覆盖容器和图标颜色。`stateLayerColor`、`rippleColor` 默认跟随内容色，可单独覆盖。 |
| `embedded` | `false` | 内嵌模式下各状态标高为 0，不绘制投影，保留状态层、焦点环和涟漪。见[导航轨](NavigationRail.md)。 |
| `focusIndicatorColor`、`shadowColor` | `secondary`、`shadow` | 覆盖焦点环和阴影颜色。 |
| `valid`、`sizeToken`、`effectiveIconSize`、`effectiveRadius`、`fabElevation` | 只读 | 配置有效性和当前尺寸、圆角、标高。未知尺寸、颜色样式或无效名称会隐藏按钮并禁用输入。 |

## 尺寸与布局

`Appearance.fab.sizes` 默认值如下，单位为 Qt 逻辑像素。视觉容器也是最小触控目标，`Layout.minimumWidth` 和 `Layout.minimumHeight` 保留该尺寸。

| `size` | 容器 | 图标 | 圆角 | 屏幕上的推荐场景 |
| --- | ---: | ---: | ---: | --- |
| `fab` | 56 × 56 | 24 | 16 | 紧凑窗口；M3 Expressive 名称为 FAB，不是已弃用的 Small FAB。 |
| `medium` | 80 × 80 | 28 | 20 | 多数情况推荐；适用于紧凑和中型窗口。 |
| `large` | 96 × 96 | 36 | 28 | 需要更突出主操作的宽屏布局。 |

## 配色与状态

`variant` 对应同名的 `Theme.colors` 容器角色。浅色和深色主题切换时，默认颜色随之更新，实例覆盖值保留。

| `variant` | 容器 | 图标 / 状态反馈 |
| --- | --- | --- |
| `primaryContainer` | `primaryContainer` | `onPrimaryContainer` |
| `secondaryContainer` | `secondaryContainer` | `onSecondaryContainer` |
| `tertiaryContainer` | `tertiaryContainer` | `onTertiaryContainer` |
| `primary` | `primary` | `onPrimary` |
| `secondary` | `secondary` | `onSecondary` |
| `tertiary` | `tertiary` | `onTertiary` |

- 默认、键盘聚焦和按下时标高为 6（系统层级 3），仅悬停时为 8（层级 4）。悬停和聚焦分别显示 8%、10% 状态层。按下时只显示 10% 有界涟漪，淡出后恢复状态层。
- 禁用时标高为 0，不接受输入。容器和图标分别为 `onSurface` 的 10% 和 38%。M3 无障碍指南建议操作不可用时隐藏 FAB，而非禁用。
- `Appearance.fab` 控制标高、焦点环和禁用不透明度。容器颜色过渡 200 ms，涟漪淡入、扩散、淡出分别为 75、225、150 ms。内部 `SurfaceShadow` 用 Qt Canvas 绘制阴影，效果受渲染后端影响。

## 交互与无障碍

点击、触摸或用 Tab 聚焦后按空格、Return 或数字键盘 Enter 激活。键盘聚焦显示外焦点环（宽 3、外间距 2）。`Accessible.Button` 使用 `text` 作为名称，图标不单独朗读。

内置 [Plain Tooltip](Tooltip.md) 使用同一标签。悬停或键盘聚焦 500 ms 后显示，也可长按触发；离开后默认暂留 1500 ms。配色为 `inverseSurface` / `inverseOnSurface`，最小高度 24、圆角 4。优先位于按钮下方，距按钮或焦点环外缘 4，下方空间不足时翻到上方。

## Gallery 与限制

在 Gallery 中切换三档尺寸和六种配色，检查浅色与深色主题下的提示、焦点、按下、禁用和键盘激活。

图标依赖系统字体 Material Symbols Rounded。不提供 `surface` 配色或 Small FAB。删除、警告和次要操作不宜使用 FAB。
