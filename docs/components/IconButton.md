# IconButton 图标按钮

[返回组件总览](../components.md) · [IconButton.qml](../../src/components/IconButton/IconButton.qml)

用单个图标执行操作或切换选择。`text` 提供提示和无障碍名称，不在按钮内显示。需要可见文字时用 [Button](Button.md)。

官方依据（Material Design 3 Expressive）：[概览](https://m3.material.io/components/icon-buttons/overview) · [使用指南](https://m3.material.io/components/icon-buttons/guidelines) · [规格与令牌](https://m3.material.io/components/icon-buttons/specs) · [无障碍](https://m3.material.io/components/icon-buttons/accessibility)

## 用法

```qml
import MD3E.Components as M

M.IconButton {
    text: "收藏"
    iconName: "favorite"
    variant: "tonal"
    checkable: true
    widthOption: "wide"
}
```

## 公开接口

基于 Qt 6.8+ 的 `QtQuick.Templates.AbstractButton`。作为视图委托时，显式声明所需的 `required property`（如 `modelData`）。

| 属性 | 默认值与行为 |
| --- | --- |
| `iconName`、`text` | 均必填，分别为 Material Symbols Rounded 字形名称和动作说明。 |
| `variant`、`size`、`shape`、`widthOption` | 默认 `filled`、`small`、`round`、`uniform`。尺寸和配色见下表。 |
| `checkable`、`checked` | 默认是普通按钮，响应 `clicked()`。开启切换后用 `checked` 读写选择，用户切换时发出 `toggled()`，不要在 `onClicked` 中再次取反。 |
| `selectedIconName`、`iconFill` | 未指定选中图标时沿用 `iconName`。普通和已选中图标默认填充，切换按钮未选中时为线框；可用 `iconFill` 覆盖。 |
| `iconRotation`、`iconSize` | 旋转角度默认 0。尺寸默认 `-1`，正数覆盖图标大小，不改变容器。 |
| `selected`、`effectiveIconName`、`valid` | 只读。`selected` 等于 `checkable && checked`。`text`、`iconName` 或当前图标名为空白，或样式、尺寸、形状、宽度模式不合法时，`valid` 为假。 |

## 尺寸与布局

下表为视觉容器和图标的默认尺寸，单位为 Qt 逻辑像素。`Appearance.iconButton.sizes` 支持整体替换尺寸表，保留五档及其字段。`containerWidth`、`containerHeight` 表示设计尺寸，`effectiveIconSize` 和 `effectiveRadius` 表示当前图标尺寸和目标圆角。

| `size` | 高 | `narrow` 宽 | `uniform` 宽 | `wide` 宽 | 图标 | 方形 / 按下圆角 | 描边 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `extraSmall` | 32 | 28 | 32 | 40 | 20 | 12 / 8 | 1 |
| `small` | 40 | 32 | 40 | 52 | 24 | 12 / 8 | 1 |
| `medium` | 56 | 48 | 56 | 72 | 24 | 16 / 12 | 1 |
| `large` | 96 | 64 | 96 | 128 | 32 | 28 / 16 | 2 |
| `extraLarge` | 136 | 104 | 136 | 184 | 40 | 28 / 16 | 3 |

- `round` 的圆角为容器短边的一半，`square` 采用表中方形圆角。切换选中后两者互换。按下时统一使用当前档位的按下圆角；释放或取消后恢复对应轮廓。
- 隐式尺寸和布局最小尺寸按每个方向至少 48 计算（`Appearance.iconButton.minimumTarget`）。视觉容器居中，透明边缘也响应输入。例如 `small` 窄版显示 32 × 40，目标为 48 × 48；宽版显示 52 × 40，目标为 52 × 48。不要强制缩小布局或裁切外焦点环。

作为 [ButtonGroup](ButtonGroup.md) 的直接子项时，由组管理尺寸、形状和布局。标准组按 `widthOption` 对应的宽度联动，连接组统一等宽。

## 配色与状态

每格为 `Theme.colors` 的容器 / 图标角色。`outlined` 透明底时使用 `outlineVariant` 描边，选中后取消描边。`standard` 默认无底色和描边。

| `variant` | 普通 | 切换未选中 | 切换已选中 |
| --- | --- | --- | --- |
| `filled` | `primary` / `onPrimary` | `surfaceContainer` / `onSurfaceVariant` | `primary` / `onPrimary` |
| `tonal` | `secondaryContainer` / `onSecondaryContainer` | 同普通 | `secondary` / `onSecondary` |
| `outlined` | 透明 / `onSurfaceVariant` | 同普通 | `inverseSurface` / `inverseOnSurface` |
| `standard` | 透明 / `onSurfaceVariant` | 同普通 | 透明 / `primary` |

- 在[工具栏](HorizontalFloatingToolbar.md)内，`standard` / `tonal` 默认透明底并使用工具栏内容色，选中保持圆形：标准工具栏用 `secondaryContainer` / `onSecondaryContainer`，鲜明工具栏用 `surfaceContainer` / `onSurface`。按下形变和显式颜色覆盖仍保留；工具栏外遵循上表。
- `containerColor`、`contentColor`、`outlineColor` 可覆盖启用态。`stateLayerColor`、`rippleColor` 默认跟随实际 `contentColor`，可独立覆盖。自定义时保持图标相对背景至少 3:1 的对比度。

- 禁用时图标为 `onSurface` 38%，有填充的容器为 `onSurface` 10%，透明底保持透明，原有描边为 `outlineVariant`。透明度分别由 `Appearance.iconButton.disabledContentOpacity` 和 `disabledContainerOpacity` 控制。禁用后无输入反馈。

## 交互与无障碍

- 悬停显示 8% [状态层](StateLayer.md)，键盘聚焦为 10%。按下时只显示 10% [有界涟漪](RippleEffect.md)，淡出结束后才恢复状态层。鼠标或触摸从按下点扩散，透明边缘映射至容器边界；拖出后在外部释放不激活。
- Tab / Shift+Tab 移动焦点，空格沿用 Qt 原生行为。Return 或数字键盘 Enter 调用 `click()`，忽略自动重复。键盘激活从中心扩散。`focusIndicatorColor` 默认 `secondary`，焦点环宽 3、外间距 2（`Appearance.iconButton.focusThickness`、`focusOffset`）。
- 自身或祖先隐藏时取消按压并释放焦点。无效配置默认隐藏，即使强制显示也不接受输入；恢复有效后沿用调用方的 `enabled` 绑定。辅助技术读取按钮名称、可切换性和选中状态，装饰内容不重复朗读。
- 圆角过渡使用 `Appearance.animation.expressiveFastSpatial`（350 ms 贝塞尔近似，不模拟物理弹簧），容器颜色过渡 200 ms。涟漪淡入、扩散、淡出分别为 75、225、150 ms。

内置 [Plain Tooltip](Tooltip.md)：悬停或键盘聚焦 500 ms 后显示，也可长按触发；离开后默认暂留 1500 ms。最小高度 24、水平内边距 8、圆角 4，配色为 `inverseSurface` / `inverseOnSurface`。提示与可见背景或键盘焦点环的外缘相距 4，不重复计入触控留白；窗口边缘空间不足时翻侧。

## Gallery 与限制

在 Gallery 中点击配色、尺寸和宽度样例，右侧面板可切换按钮模式、形状、启用状态和动作图标。禁用仅针对当前预览。切换动作或退出切换模式会清除选中状态，切换视觉样式不会更改选择。

图标依赖系统字体 Material Symbols Rounded。请使用支持填充轴的字形，或通过 `selectedIconName` 提供可辨识的选中图标。
