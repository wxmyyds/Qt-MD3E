# Button

`MD3E.Components` — MD3E 通用按钮，组合 `StateLayer` 状态层与 `RippleEffect` 涟漪，支持 `filled` / `tonal` / `outlined` / `text` 四种变体和四档尺寸。

## 外观与视觉状态

- 基础形态：完整胶囊形（radius = `height / 2`），所有尺寸默认一致。
- `filled`：`Theme.colors.primary` 容器 + `Theme.colors.onPrimary` 内容。
- `tonal`：`Theme.colors.secondaryContainer` 容器 + `Theme.colors.onSecondaryContainer` 内容。
- `outlined`：透明容器 + 1 像素 `Theme.colors.outline` 描边 + `Theme.colors.onSurfaceVariant` 内容与图标。
- `text`：透明容器、无描边 + `Theme.colors.primary` 内容，纯文本变体，不显示图标（传入 `iconName` 也会被忽略）。
- 按下：圆角从胶囊形形变到 `Appearance.rounding.small`（12），由 `RippleEffect` 表现按下涟漪与 0.10 的按下不透明度（不再叠加深色 pressed 状态层）。
- 悬停 / 聚焦：由内部 `StateLayer` 以当前内容色叠加，透明度沿用 `Appearance.interaction`（hover 0.08、focus 0.10）；悬停直接读取按钮自身的 `hovered`。
- 禁用：容器色使用 `Theme.colors.onSurface` @ 0.12（`outlined` 与 `text` 保持透明），`outlined` 描边使用 `Theme.colors.onSurface` @ 0.12，内容色使用 `Theme.colors.onSurface` @ 0.38；状态层与涟漪不生效。

## 配色角色

| 变体 | 容器色 `containerColor` | 内容色 `contentColor` | 状态层 `stateLayerColor` | 涟漪 `rippleColor` |
| --- | --- | --- | --- | --- |
| `filled` | `Theme.colors.primary` | `Theme.colors.onPrimary` | `Theme.colors.onPrimary` | `Theme.colors.onPrimary` |
| `tonal` | `Theme.colors.secondaryContainer` | `Theme.colors.onSecondaryContainer` | `Theme.colors.onSecondaryContainer` | `Theme.colors.onSecondaryContainer` |
| `outlined` | 透明（1px `Theme.colors.outline` 描边） | `Theme.colors.onSurfaceVariant` | `Theme.colors.onSurfaceVariant` | `Theme.colors.onSurfaceVariant` |
| `text` | 透明 | `Theme.colors.primary` | `Theme.colors.primary` | `Theme.colors.primary` |

状态层与涟漪颜色默认都跟随当前内容色（`defaultContentColor`），即 `filled` / `tonal` 使用对应 on 颜色、`outlined` 使用灰色 `Theme.colors.onSurfaceVariant`、`text` 使用 `Theme.colors.primary`。`containerColor`、`contentColor`、`stateLayerColor`、`rippleColor`、`outlineColor` 均可直接覆盖；未覆盖时按 `variant` 取默认角色。禁用态的容器、描边与内容颜色由 `Theme.colors.onSurface` 按透明度派生。

内容模式由 `contentMode` 控制：`filled` / `tonal` / `outlined` 在 `"text"`（默认）下为纯文本，在 `"iconText"` 下显示 `iconName` 指定的图标与文字，在 `"iconOnly"` 下只显示 `iconName` 指定的图标并隐藏文字（仍保持按钮的胶囊外形、尺寸高度和最小宽度，不是 1:1 的 IconButton）；`text` 变体固定为无图标纯文本，忽略 `contentMode`。

## 尺寸与圆角

| `size` | 高度 | 水平内边距 `contentPadding` | 图标尺寸 | 字体 token |
| --- | --- | --- | --- | --- |
| `small` | 32 | 16 | 16 | `Typography.labelLarge` |
| `medium`（默认） | 40 | 24 | 18 | `Typography.labelLarge` |
| `large` | 56 | 32 | 24 | `Typography.titleSmall` |
| `extraLarge` | 96 | 40 | 32 | `Typography.titleLarge` |

- `implicitWidth = max(64, 内容行宽 + contentPadding * 2)`，高度由 `size` 决定。
- `fontSize`、`iconSize` 默认 `-1` 表示跟随尺寸 token；设为正数可独立覆盖字体像素大小和图标尺寸，不影响尺寸几何。
- 圆角：默认 `height / 2`（胶囊形）；按下时形变为 `Appearance.rounding.small`。`StateLayer` 与 `RippleEffect` 的裁剪圆角绑定到表面实际的动画圆角，形变过程中保持一致。
- `iconOnly` 模式仍按 `max(64, 图标尺寸 + contentPadding * 2)` 计算宽度（`small` 64×32、`medium` 66×40、`large` 88×56、`extraLarge` 112×96），保持按钮外形而非 1:1 图标按钮。
- 图标与文字间距：`small` / `medium` / `large` 为 8，`extraLarge` 为 12；仅当图标与文字同时显示时才应用间距。

## 动效

- 圆角：`Appearance.animation.expressiveFastSpatial`（按下 / 释放时在胶囊与 12 之间过渡）。
- 容器色变化：`Appearance.animation.expressiveEffects`。
- 状态层：hover 进入 / 离场 15ms 线性，focus 进入 45ms 线性（`Appearance.interaction`）。
- 涟漪：从 `pressX/pressY` 起半径为 `max(w, h) * 0.3`，在 225ms 内以 FastOutSlowIn 扩散到 `sqrt(w² + h²) / 2 + 10` 并平滑移动到按钮中心；75ms 淡入到 `rippleOpacity`（0.10），松手后在扩散完成时开始 150ms 淡出。受容器圆角裁剪。

## 公开接口

基于 `QtQuick.Templates.Button`，具备其 `text`、`enabled`、`down`、`hovered`、`clicked()`、`visualFocus` 等能力，另增加：

- `variant: string` — `"filled"`（默认）/ `"tonal"` / `"outlined"` / `"text"`。
- `size: string` — `"small"` / `"medium"`（默认）/ `"large"` / `"extraLarge"`。
- `contentMode: string` — `"text"`（默认，纯文本）/ `"iconText"`（图标 + 文字）/ `"iconOnly"`（仅图标，隐藏文字但保留按钮胶囊外形、尺寸高度与最小宽度）；仅对 `filled` / `tonal` / `outlined` 生效，`text` 变体恒为纯文本。
- `iconName: string` — Material Symbols 名称，在 `contentMode: "iconText"` / `"iconOnly"` 且非 `text` 变体时显示。
- `fontSize: real`、`iconSize: real` — `<= 0` 使用尺寸默认值。
- `containerColor`、`contentColor`、`stateLayerColor`、`rippleColor`、`outlineColor` — 颜色覆盖。
- 只读：`contentPadding`、`effectiveFontSize`、`effectiveIconSize`、`effectiveRadius`、`effectiveContainerColor`、`effectiveContentColor`、`effectiveOutlineColor`、`isIconOnly`、`showIcon`、`showLabel` 及 `default*Color` 系列。

注意：与 `QtQuick.Controls` 的 `Button` 同名；同时导入时使用别名（如 `import MD3E.Components as MD3E` 后写 `MD3E.Button`）。

## 依赖

- `MD3E.Color`：`ColorScheme.applyAlpha`（禁用态透明色）。
- `MD3E.Theme`：`Theme.colors`、`Appearance.rounding`、`Appearance.animation`、`Appearance.interaction`、`Typography`。
- `MD3E.Icons`：`MaterialSymbol`（图标渲染）。
- 内部：`StateLayer`、`RippleEffect`（`RippleEffect` 同时作为公开组件独立文档化）。

## 已知限制

- 涟漪由按下状态触发；键盘激活时 Qt 会把按下点设为中心，涟漪从按钮中心扩散。悬停不增加阴影高度（不实现 hover elevation）。
- 未实现 toggle/checked 视觉态，需由调用方组合；`highlighted`、`display` 等基类属性不改变视觉，仅保留基类语义。
