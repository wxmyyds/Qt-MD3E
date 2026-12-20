# IconButton 图标按钮

依据 Material Design 3 Expressive 的 [概览](https://m3.material.io/components/icon-buttons/overview)、[使用指南](https://m3.material.io/components/icon-buttons/guidelines)、[规格图与设计令牌](https://m3.material.io/components/icon-buttons/specs) 和 [无障碍说明](https://m3.material.io/components/icon-buttons/accessibility)。实现位于 `src/components/IconButton/IconButton.qml`，基于 Qt 6.8+ 的 `QtQuick.Templates.AbstractButton`。

## 用法和公开接口

```qml
import MD3E.Components

IconButton {
    text: "收藏"
    iconName: "favorite"
    variant: "tonal"
    checkable: true
    widthMode: "wide"
}
```

- `iconName` 和 `text` 均必填。仅显示居中的 Material Symbols 图标；`text` 描述动作，用于 [Tooltip](Tooltip.md) 和无障碍名称，不参与按钮布局。要同时显示图标和文字，请用 [Button](Button.md)。作为视图委托时显式声明需要的 `required property`（例如 `modelData`）。
- `checkable` 默认 `false`。普通按钮通过 `clicked` 执行动作，不改变选择。切换按钮用 Qt 的 `checked` 读写选择，用户切换发出 `toggled`；`selected` 只读，等于 `checkable && checked`。不要在 `onClicked` 中重复取反。
- `selectedIconName` 可指定选中时的不同图标，省略时使用同一图标。普通按钮使用填充图标；切换按钮未选中用线框，选中用填充。`iconFill` 可覆盖默认填充逻辑，`iconRotation` 设置旋转角度，正数 `iconSize` 覆盖图标大小而不改变容器。
- `variant` 默认 `filled`，`shape` 默认 `round`，`size` 默认 `small`，`widthMode` 默认 `default`。`valid` 反映名称及配置是否合法，空白名称或无效配置默认不显示，不自动替换为其他样式。
- 迁移旧代码时，将 `shape: "circle"` 改为 `"round"`，将可写 `selected` 改为 `checkable: true` 配合 `checked`。不再提供 `accessibleName`、`fontSize` 或可见文字布局，动作说明统一传入 `text`。

## 尺寸和形状

下表为视觉容器和图标的默认尺寸，单位为 Qt 逻辑像素。`Appearance.iconButton.sizes` 支持整体替换尺寸表，保留五档及其字段。`containerWidth`、`containerHeight` 表示设计尺寸，`effectiveIconSize` 和 `effectiveRadius` 表示当前图标尺寸和目标圆角。

| `size` | 高 | `narrow` 宽 | `default` 宽 | `wide` 宽 | 图标 | 方形 / 按下圆角 | 描边 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `extraSmall` | 32 | 28 | 32 | 40 | 20 | 12 / 8 | 1 |
| `small` | 40 | 32 | 40 | 52 | 24 | 12 / 8 | 1 |
| `medium` | 56 | 48 | 56 | 72 | 24 | 16 / 12 | 1 |
| `large` | 96 | 64 | 96 | 128 | 32 | 28 / 16 | 2 |
| `extraLarge` | 136 | 104 | 136 | 184 | 40 | 28 / 16 | 3 |

- `round` 的圆角为容器短边的一半，`square` 采用表中方形圆角。切换选中后两者互换。按下时统一使用当前档位的按下圆角；释放或取消后恢复对应轮廓。
- 隐式尺寸和布局最小尺寸按每个方向至少 48 计算（`Appearance.iconButton.minimumTarget`）。视觉容器居中，透明边缘也响应输入。例如 S 窄版显示 32 × 40，目标为 48 × 48；S 宽版显示 52 × 40，目标为 52 × 48。不要强制缩小布局或裁切外焦点环。

## 颜色和状态

每格为 `Theme.colors` 的容器 / 图标角色。`outlined` 透明底时使用 `outlineVariant` 描边，选中后取消描边。`standard` 始终无底色和描边。

| `variant` | 普通 | 切换未选中 | 切换选中 |
| --- | --- | --- | --- |
| `filled` | `primary` / `onPrimary` | `surfaceContainer` / `onSurfaceVariant` | `primary` / `onPrimary` |
| `tonal` | `secondaryContainer` / `onSecondaryContainer` | 同普通 | `secondary` / `onSecondary` |
| `outlined` | 透明 / `onSurfaceVariant` | 同普通 | `inverseSurface` / `inverseOnSurface` |
| `standard` | 透明 / `onSurfaceVariant` | 同普通 | 透明 / `primary` |

- `containerColor`、`contentColor`、`outlineColor` 可覆盖启用态。`stateLayerColor`、`rippleColor` 默认跟随实际 `contentColor`，可独立覆盖。自定义时保持图标相对背景至少 3:1 的对比度。
- 悬停状态层 8%，键盘焦点状态层 10%，`focusIndicatorColor` 默认 `secondary`。按下仅显示 10% 的有界涟漪，不与悬停或焦点状态层叠加，无额外阴影。
- 禁用时图标为 `onSurface` 38%，有填充的容器为 `onSurface` 10%，透明底保持透明，原有描边为 `outlineVariant`。透明度分别由 `Appearance.iconButton.disabledContentOpacity` 和 `disabledContainerOpacity` 控制。禁用后无输入反馈。

## 输入、动效和限制

- 鼠标或触控从按下位置扩散，透明边缘映射到容器边界；拖出并在外部释放不激活。Tab / Shift+Tab 导航，空格使用 Qt 原生行为，Return / 数字键盘 Enter 调用 `click()` 并忽略按键自动重复，键盘涟漪从中心开始。控件或祖先隐藏时释放焦点，取消未完成的按压。无效配置即使显式显示也禁用输入，恢复有效后继续使用调用方的 `enabled` 绑定。辅助技术读取 `text` 按钮名称、可切换性和选中状态，图标与状态反馈装饰不单独朗读。
- 项目使用 `Appearance.animation.expressiveFastSpatial` 的 350 ms 贝塞尔近似而非物理弹簧，容器颜色过渡 200 ms。涟漪淡入 / 扩散 / 淡出为 75 / 225 / 150 ms。焦点环宽度 / 外间距默认 3 / 2，可用 `Appearance.iconButton.focusThickness`、`focusOffset` 修改。
- [FloatingActionButton](FloatingActionButton.md) 和无可见文字的 IconButton 使用公开的 `Tooltip` 组件（`variant: "plain"`）：键盘聚焦或悬停 500 ms 后显示，也支持长按；离开触发区域后暂留 1.5 s；默认跟随 M3 Plain Tooltip 的 `inverseSurface` / `inverseOnSurface`、24 dp 最小高度、8 dp 横向留白、4 dp 圆角和 4 dp 间距。间距从可见背景或键盘焦点环的外缘计算，不重复计入触控留白。在窗口边缘将提示翻到按钮另一侧。已有可见文字的 Button 不重复显示 Tooltip。提示不会替换按钮的无障碍名称或选中状态。
- 图标依赖系统安装的 Material Symbols Rounded；请使用支持对应填充轴的字形，或通过 `selectedIconName` 提供可辨识的选中图标。作为 [ButtonGroup](ButtonGroup.md) 的直接子项时，由组管理尺寸、形状与布局。标准组以 `widthMode` 对应的容器宽度为基准做相邻联动，连接组统一等宽。
- Gallery 可分别点击配色、尺寸、宽度样例，右侧控制普通 / 切换、方形、预览启用和动作图标。禁用仅针对当前预览。切换动作或退出切换模式会清除选中状态，切换视觉样式不会更改选择。
