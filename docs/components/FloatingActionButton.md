# FloatingActionButton 悬浮操作按钮

依据 Material Design 3 Expressive 的 [概览](https://m3.material.io/components/floating-action-button/overview)、[使用指南](https://m3.material.io/components/floating-action-button/guidelines)、[规格与令牌](https://m3.material.io/components/floating-action-button/specs) 和 [无障碍说明](https://m3.material.io/components/floating-action-button/accessibility)。实现位于 `src/components/FloatingActionButton/FloatingActionButton.qml`，采用 Qt 6.8+ 的 `QtQuick.Templates.AbstractButton`。

```qml
import MD3E.Components

FloatingActionButton {
    text: "创建消息"
    iconName: "add"
    size: "medium"
    variant: "primaryContainer"
    onClicked: composeMessage()
}
```

FAB 是屏幕最重要、最常用的正向操作入口。每个可见屏幕最多展示一个；宿主将它放在滚动内容之外，并根据平台和窗口断点决定位置。紧凑窗口通常放在屏幕尾侧底部；较宽窗口可放在导航区域附近。组件不负责浮动定位、遮挡管理或随滚动切换布局。

## 接口与尺寸

| 属性 | 默认值 | 行为 |
| --- | --- | --- |
| `text` | 必填 | 描述动作的名称，用作无障碍名称和 Tooltip 文本。要求单行非空文字。 |
| `iconName` | 必填 | Material Symbols Rounded 图标名。图标使用填充样式，装饰图标不重复朗读。 |
| `size` | `medium` | `fab`、`medium` 或 `large`。Small FAB 在 Expressive 中不推荐，因此不提供。 |
| `variant` | `primaryContainer` | 六种前景 / 背景角色配色，见下表。 |
| `iconSize` | 按尺寸令牌 | 正数可覆盖图标大小，不改变容器尺寸。 |
| `containerColor`、`contentColor` | 随 `variant` 和主题 | 覆盖容器和图标颜色。`stateLayerColor`、`rippleColor` 默认跟随内容色，可单独覆盖。 |
| `focusIndicatorColor`、`shadowColor` | `secondary`、`shadow` | 覆盖焦点环和阴影颜色。 |
| `valid`、`sizeToken`、`effectiveIconSize`、`effectiveRadius`、`fabElevation` | 只读 | 配置有效性和当前尺寸、圆角、标高。未知尺寸、颜色样式或无效名称会隐藏按钮并禁用输入。 |

默认尺寸为 Qt 逻辑像素，参考 M3 Expressive FAB 尺寸令牌：

| `size` | 容器 | 图标 | 圆角 | 屏幕上的推荐场景 |
| --- | ---: | ---: | ---: | --- |
| `fab` | 56 × 56 | 24 | 16 | 紧凑窗口；M3 Expressive 名称为 FAB，不是已弃用的 Small FAB。 |
| `medium` | 80 × 80 | 28 | 20 | 多数情况推荐；适用于紧凑和中型窗口。 |
| `large` | 96 × 96 | 36 | 28 | 需要更突出主操作的宽屏布局。 |

容器视觉尺寸也是最小触控目标。通过 `Layout.minimumWidth` 和 `Layout.minimumHeight` 保留最小尺寸。由于 Qt Quick 的上下文像素与设备密度因子由宿主控制，上表以项目逻辑像素实现这些设计值。

## 配色与反馈

`variant` 选择 M3 Expressive 语义颜色，所有样式均使用相应的 `on` 角色作为图标、状态层和涟漪颜色：

| `variant` | 容器 | 图标 / 状态反馈 |
| --- | --- | --- |
| `primaryContainer` | `primaryContainer` | `onPrimaryContainer` |
| `secondaryContainer` | `secondaryContainer` | `onSecondaryContainer` |
| `tertiaryContainer` | `tertiaryContainer` | `onTertiaryContainer` |
| `primary` | `primary` | `onPrimary` |
| `secondary` | `secondary` | `onSecondary` |
| `tertiary` | `tertiary` | `onTertiary` |

浅色、深色主题自动更新语义角色；颜色覆盖保留调用方值。组件不提供已弃用的 `surface` 配色。悬停使用 8% 状态层，键盘焦点使用 10% 状态层，按下使用 10% 有界涟漪并隐藏状态层。标高默认、聚焦和按下为 6，悬停为 8（对应系统标高层级 3 / 4 / 3 / 3）；键盘焦点与悬停同时存在时以焦点标高为准。阴影由内部 `SurfaceShadow` 用 Qt Canvas 绘制，受渲染后端影响。配置值位于 `Appearance.fab`，状态层、涟漪、颜色和标高使用 Expressive 动画令牌过渡。

`text` 同时提供按钮的 `Accessible.name` 和 Plain Tooltip 文本。悬停或键盘聚焦 500 ms 后显示，也支持长按；指针离开或失焦后暂留 1.5 s。Tooltip 使用 `inverseSurface` / `inverseOnSurface` 配色、最小高度 24 dp、4 dp 圆角，优先显示在按钮下方，与按钮或焦点环相隔 4 dp；下方空间不足时移到上方。FAB 是普通操作按钮，不切换 `checked` 状态；空格、Return 和数字键盘 Enter 执行动作。Tooltip 的公开规格见 [Tooltip](Tooltip.md)。

## 限制与宿主职责

- FAB 表达一个清晰的主要正向操作，例如创建、编辑或开始流程。不要将它用于删除、警告、次要操作或可由工具栏直接提供的控制。
- 为避免主操作在页面滚动时消失，FAB 必须由宿主叠放在可滚动内容之外。M3 也建议页面上最多显示一个。导航、边距、响应式位置和不遮挡其他焦点环的布局均由宿主实现。
- M3 无障碍指南建议不要禁用 FAB；当该操作不可用时，宿主应隐藏它。组件仍提供 Qt 通用 `enabled` 行为以匹配按钮输入模型，并对禁用输入应用库的禁用透明度。
- 需要文字标签时使用[ExtendedFloatingActionButton](ExtendedFloatingActionButton.md)，不要把标签添加到本组件。Small FAB 已不推荐，本实现不暴露该兼容尺寸。
- Gallery 的「FAB 悬浮操作按钮」页展示三档尺寸、六种配色、Tooltip、主题、焦点、按压、禁用和键盘激活。
