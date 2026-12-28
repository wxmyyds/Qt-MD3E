# Button 按钮

[返回组件总览](../components.md) · [Button.qml](../../src/components/Button/Button.qml)

用带文字的按钮执行操作或切换选择。可在文字前添加图标；只显示图标时用 [IconButton](IconButton.md)。

官方依据（Material Design 3 Expressive）：[概览](https://m3.material.io/components/buttons/overview) · [使用指南](https://m3.material.io/components/buttons/guidelines) · [规格与令牌](https://m3.material.io/components/buttons/specs) · [无障碍](https://m3.material.io/components/buttons/accessibility)

## 用法

```qml
import MD3E.Components as M

M.Button {
    text: checked ? "已收藏" : "收藏"
    iconName: "favorite"
    variant: "tonal"
    shape: "round"
    checkable: true
}
```

## 公开接口

基于 Qt 6.8+ 的 `QtQuick.Templates.Button`。作为视图委托时，显式声明所需的 `required property`（如 `modelData`）。

| 属性 | 默认值与行为 |
| --- | --- |
| `text`、`iconName` | `text` 必填，须为非空单行纯文本，同时用作无障碍名称。`iconName` 默认为空，指定后显示前置图标。 |
| `variant`、`size`、`shape` | 默认 `filled`、`small`、`round`。配色与尺寸见下表，形状也可选 `square`。 |
| `checkable`、`checked` | 默认是普通按钮，响应 `clicked()`。设 `checkable: true` 后用 `checked` 读写选择，用户切换时发出 `toggled()`，不要在 `onClicked` 中再次取反。 |
| `contentPadding: real` | 每侧水平内边距，默认取当前尺寸令牌。可设非负有限值；非对称布局用 Qt 的 `leftPadding`、`rightPadding`。 |
| `fontSize`、`iconSize` | 默认均为 `-1`，正数覆盖字号或图标尺寸。只读 `effectiveFontSize`、`effectiveIconSize` 给出实际值。 |
| `selected`、`valid` | 只读。`selected` 等于 `checkable && checked`。标签无效、样式或尺寸不受支持、形状未知，或在 `text` 配色下启用切换时，`valid` 为假。 |

作为 [ButtonGroup](ButtonGroup.md) 的直接子项时，组统一管理尺寸、形状与布局；连接组的左右圆角可不同。`text` 样式只适用于独立模式下的普通按钮。

## 尺寸与布局

尺寸单位为 Qt 逻辑像素。`Appearance.button.sizes` 提供五档默认值；全局自定义时替换完整的尺寸表，保留各档位及字段。`font` 指向 `Typography` 样式，跟随 `Fonts.ui`。

| `size` | 容器高 | 单侧内边距 | 图标 / 间距 | 方形 / 按下圆角 | 描边 | 排版 |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| `extraSmall` | 32 | 12 | 20 / 4 | 12 / 8 | 1 | `labelLarge` |
| `small` | 40 | 16 | 20 / 8 | 12 / 8 | 1 | `labelLarge` |
| `medium` | 56 | 24 | 24 / 8 | 16 / 12 | 1 | `titleMedium` |
| `large` | 96 | 48 | 32 / 12 | 28 / 16 | 2 | `headlineSmall` |
| `extraLarge` | 136 | 64 | 40 / 16 | 28 / 16 | 3 | `headlineLarge` |

圆形轮廓的半径为容器高度的一半。`containerHeight` 允许随过大的内容增高。隐式尺寸和布局最小尺寸保证至少 48 × 48 的交互区域（`Appearance.button.minimumTarget`）；普通按钮还遵循 `ButtonDefaults.MinWidth` 的 58 dp 最小宽度（`Appearance.button.minWidth`），切换按钮和拆分按钮各段不额外加宽。最小两档的视觉容器在其中垂直居中，透明边缘也可点击。布局应预留焦点环空间，避免强制缩小控件或裁切过长的标签。

内容按实际宽度测量，加宽时整组居中。将 Qt 布局镜像传递给子项时，前置图标位于右侧。选中时 `round` 与 `square` 互换，按下时统一采用表中按下圆角，释放或取消后恢复。切换按钮未选中时用线框图标，选中及普通按钮用填充图标。

## 配色与状态

各格为 `Theme.colors` 的容器 / 内容角色，文字与图标共用内容色。

| `variant` | 普通 | 切换未选中 | 切换已选中 |
| --- | --- | --- | --- |
| `elevated` | `surfaceContainerLow` / `primary` | 同普通 | `primary` / `onPrimary` |
| `filled` | `primary` / `onPrimary` | `surfaceContainer` / `onSurfaceVariant` | `primary` / `onPrimary` |
| `tonal` | `secondaryContainer` / `onSecondaryContainer` | 同普通 | `secondary` / `onSecondary` |
| `outlined` | 透明 / `onSurfaceVariant` | 同普通 | `inverseSurface` / `inverseOnSurface`，无描边 |
| `text` | 透明 / `primary` | 不支持 | 不支持 |

- 在[工具栏](HorizontalFloatingToolbar.md)内，`text` 样式默认使用所在工具栏的内容色，不改变填充、描边按钮的强调色；显式 `contentColor` 覆盖保留。
- `containerColor`、`contentColor`、`outlineColor` 可覆盖启用态，默认描边为 `outlineVariant`。`stateLayerColor`、`rippleColor` 默认跟随实际 `contentColor`，也可独立覆盖。`shadowColor` 默认 `shadow`。
- `elevation` 可覆盖投影使用的标高（逻辑像素）。独立 `elevated` 按钮静止、聚焦和按下为 1，悬停升至 3；`tonal` 和切换式 `filled` 仅悬停时为 1。数值 1 和 3 分别取自 `Appearance.button.restingElevation` 和 `hoveredElevation`。[ButtonGroup](ButtonGroup.md) 内的按钮悬停不额外抬升。
- 普通 `filled`、`outlined` 和 `text` 默认不绘制阴影。虽然 `filled` 悬停令牌为系统层级 1，本库按[普通与切换按钮的状态图](https://m3.material.io/components/buttons/specs)区分两者：普通 `filled` 只显示悬停状态层。这是本库的[标高表现](https://m3.material.io/styles/elevation)选择，不是所有平台的强制规则。
- 禁用时不响应输入，无阴影、状态层、焦点环和涟漪。内容为 `onSurface` 38%，普通或未选中的 `outlined` 保留透明底和 `outlineVariant` 描边，其余容器（包括 `text`）为 `onSurface` 10%。百分比分别来自 `Appearance.button.disabledContentOpacity`、`disabledContainerOpacity`。

## 交互与无障碍

- 悬停显示 8% [状态层](StateLayer.md)，键盘聚焦为 10%。按下时只显示 10% [有界涟漪](RippleEffect.md)，淡出结束后才恢复状态层。鼠标或触摸从按下点扩散，透明边缘映射至容器边界；拖出后在外部释放不激活。
- Tab / Shift+Tab 移动焦点，空格沿用 Qt 原生行为。Return 或数字键盘 Enter 调用 `click()`，忽略自动重复。键盘激活从中心扩散。`focusIndicatorColor` 默认 `secondary`，焦点环宽 3、外间距 2（`Appearance.button.focusThickness`、`focusOffset`）。
- 自身或祖先隐藏时取消按压并释放焦点。无效配置默认隐藏，即使强制显示也不接受输入；恢复有效后沿用调用方的 `enabled` 绑定。辅助技术读取按钮名称、可切换性和选中状态，装饰内容不重复朗读。
- 圆角过渡使用 `Appearance.animation.expressiveFastSpatial`（350 ms 贝塞尔近似，不模拟物理弹簧），容器颜色过渡 200 ms。涟漪淡入、扩散、淡出分别为 75、225、150 ms。

## Gallery 与限制

在 Gallery 中点击配色和尺寸样例，切换形状、前置图标、切换模式及预览的启用状态。禁用预览不影响样例；选择 `text` 会退出切换模式并清除选择。

图标依赖系统字体 Material Symbols Rounded。阴影由内部 `SurfaceShadow` 用 Qt Canvas 绘制，随圆角变化，模糊效果受渲染后端影响。
