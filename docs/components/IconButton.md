# IconButton

`MD3E.Components` — MD3E 图标按钮，组合 `StateLayer` 状态层与 `RippleEffect` 涟漪，支持 `filled` / `tonal` / `outlined` / `standard` 四种变体、圆形与方形两种外形和四档尺寸，并可切换 `selected` 选中状态。

## 外观与视觉状态

- 基础形态：正方形点击区域，默认圆形（`shape: "circle"`，radius = `height / 2`）；`shape: "square"` 时使用按尺寸递增的圆角。
- `filled`：`Theme.colors.primary` 容器 + `Theme.colors.onPrimary` 内容。
- `tonal`：`Theme.colors.secondaryContainer` 容器 + `Theme.colors.onSecondaryContainer` 内容。
- `outlined`：透明容器 + 1 像素 `Theme.colors.outline` 描边 + `Theme.colors.onSurfaceVariant` 内容；选中时内容转为 `Theme.colors.primary`。
- `standard`：透明容器、无描边 + `Theme.colors.onSurfaceVariant` 内容；选中时内容转为 `Theme.colors.primary`。
- 选中：`selected` 控制图标使用 `selectedIconName`（若提供）以及内容颜色；`filled` / `tonal` 的容器色不随选中变化，`outlined` / `standard` 选中时内容转为 `Theme.colors.primary`。
- 悬停 / 聚焦：由内部 `StateLayer` 叠加，透明度沿用 `Appearance.interaction`（hover 0.08、focus 0.10），状态层颜色随变体与选中态取内容色（`filled` / `tonal` 使用对应 on 颜色）。
- 按下：圆形外形圆角形变为 `Appearance.rounding.small`（12）；方形外形在非 `small` 尺寸下圆角形变为 `squareRadius - 4`；按下由 `RippleEffect` 表现涟漪与 0.10 的按下不透明度。
- 禁用：容器色使用 `Theme.colors.onSurface` @ 0.12，内容色使用 `Theme.colors.onSurface` @ 0.38；描边、状态层与涟漪均不生效。

## 配色角色

| 变体 | 容器色 `containerColor` | 未选中内容色 | 选中内容色 | 状态层 / 涟漪色 |
| --- | --- | --- | --- | --- |
| `filled` | `Theme.colors.primary` | `Theme.colors.onPrimary` | `Theme.colors.onPrimary` | 同当前内容色 |
| `tonal` | `Theme.colors.secondaryContainer` | `Theme.colors.onSecondaryContainer` | `Theme.colors.onSecondaryContainer` | 同当前内容色 |
| `outlined` | 透明 | `Theme.colors.onSurfaceVariant` | `Theme.colors.primary` | 同当前内容色 |
| `standard` | 透明 | `Theme.colors.onSurfaceVariant` | `Theme.colors.primary` | 同当前内容色 |

- 状态层颜色 `stateLayerColor` 与涟漪色 `rippleColor` 默认取当前生效的内容色（`contentColor`），未选中时 `outlined` / `standard` 为灰色 `Theme.colors.onSurfaceVariant`，选中时为 `Theme.colors.primary`。
- `containerColor`、`contentColor`、`stateLayerColor`、`rippleColor` 均可直接覆盖；未覆盖时按 `variant` 与 `selected` 取默认角色。
- 描边颜色固定使用 `Theme.colors.outline`；禁用态的容器与内容颜色由 `Theme.colors.onSurface` 按透明度派生。

## 尺寸与圆角

| `size` | 控件边长 | 图标尺寸 | 文字像素 | 文字附加内边距 `textPadding` | 方形圆角 `squareRadius` |
| --- | --- | --- | --- | --- |
| `small` | 32 | 16 | `Typography.labelMedium` | 12 | `Appearance.rounding.small`（12） |
| `medium`（默认） | 40 | 18 | `Typography.labelLarge` | 12 | `Appearance.rounding.normal`（17） |
| `large` | 56 | 24 | `Typography.titleSmall` | 16 | `Appearance.rounding.large`（23） |
| `extraLarge` | 96 | 32 | `Typography.titleLarge` | 24 | `Appearance.rounding.extraLarge`（28） |

- `implicitHeight` 固定为尺寸 token 的 `controlSize`；`implicitWidth` 在未设置 `text` 时为 `controlSize`（方形），设置 `text` 时取 `max(controlSize, 内容行宽 + textPadding)`。
- 圆形外形圆角为 `height / 2`，按下时形变为 `Appearance.rounding.small`（12）；方形外形在按下且尺寸非 `small` 时圆角形变为 `squareRadius - 4`。
- `fontSize`、`iconSize` 默认 `-1` 表示跟随尺寸 token；设为正数可独立覆盖文字像素大小和图标尺寸，不影响点击区域几何。
- 图标与文字间距：仅当同时存在图标和文字时为 4。

## 动效

- 圆角：按下 / 释放时（圆形与方形外形）使用 `Appearance.animation.expressiveFastSpatial` 过渡。
- 容器色变化：`Appearance.animation.expressiveEffects`。
- 状态层：hover 进入 / 离场 15ms 线性，focus 进入 45ms 线性（`Appearance.interaction`）。
- 涟漪：从 `pressX/pressY` 起半径为 `max(w, h) * 0.3`，225ms 内以 FastOutSlowIn 扩散到 `sqrt(w² + h²) / 2 + 10` 并移动到中心；75ms 淡入到 `rippleOpacity`（0.10），松手后在扩散完成时开始 150ms 淡出；受当前圆角裁剪。

## 公开接口

基于 `QtQuick.Templates.AbstractButton`（因此具备 `text`、`enabled`、`down`、`hovered`、`pressed`、`clicked()`、`visualFocus` 等能力），另增加：

- `variant: string` — `"filled"` / `"tonal"` / `"outlined"` / `"standard"`（默认）。
- `shape: string` — `"circle"`（默认）/ `"square"`。
- `size: string` — `"small"` / `"medium"`（默认）/ `"large"` / `"extraLarge"`。
- `iconName: string` — Material Symbols 名称，图标只用图标名配置；空字符串表示不显示图标。
- `selectedIconName: string` — `selected` 为真时替换显示的图标名，空字符串表示沿用 `iconName`。
- `selected: bool` — 选中状态；与继承自 `AbstractButton` 的 `checked` 双向同步，`toggle()` / `click()` 也会更新 `selected`。
- `iconFill: real`（默认 1）、`iconRotation: real`（默认 0）— Material Symbols 变体参数。
- `fontSize: real`、`iconSize: real` — `<= 0` 使用尺寸默认值。
- `accessibleName: string` — 无障碍名称；为空时回退到 `text`。
- `containerColor`、`contentColor`、`stateLayerColor`、`rippleColor` — 颜色覆盖。
- 只读：`effectiveIconName`、`effectiveIconSize`、`effectiveFontSize`、`effectiveRadius`、`effectiveContainerColor`、`effectiveContentColor`、`effectiveStateLayerColor`、`effectiveRippleColor`、`effectiveAccessibleName` 及 `default*Color` 系列。

## 已知限制

- `text` 需要显式设置才会显示文字；本组件定位为图标按钮，文字与图标同时显示时按尺寸固定 40px 高度的单行布局排布。
- 未内置悬停提示浮层；`accessibleName` / `text` 仅用于无障碍与自动化，提示浮层留给后续专门组件或应用层实现。悬停不增加阴影高度（不实现 hover elevation）。
- 图标字体依赖系统已安装的 Material Symbols Rounded 字体（与 `MD3E.Icons` 一致）。
