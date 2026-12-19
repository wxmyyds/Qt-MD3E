# Button

`MD3E.Components` — MD3E 通用按钮，组合 `StateLayer` 状态层与 `RippleEffect` 涟漪，通过 `variant`、`contentMode` 与 `shape` 同时覆盖文本按钮和图标按钮，使用统一的四档尺寸。

## 外观与视觉状态

- 文本按钮形态（`contentMode: "text"` / `"iconText"`）：完整胶囊形（radius = `height / 2`），所有尺寸默认一致。
- 图标按钮形态（`contentMode: "iconOnly"`）：正方形控制区（`implicitWidth = implicitHeight`），`shape: "circle"` 时圆角为 `height / 2`，`shape: "square"` 时圆角取尺寸 token 的 `squareRadius`（`small` 12 / `medium` 17 / `large` 23 / `extraLarge` 28）。
- `filled`：`colPrimary` 容器 + `colOnPrimary` 内容。
- `tonal`：`colSecondaryContainer` 容器 + `colOnSecondaryContainer` 内容。
- `outlined`：透明容器 + 1 像素 `colOutline` 描边；文本形态内容用 `colPrimary`，图标形态未选中内容用 `colOnSurfaceVariant`、选中用 `colPrimary`。
- `standard`：透明容器、无描边；图标形态未选中内容用 `colOnSurfaceVariant`、选中用 `colPrimary`；非图标形态内容用 `colPrimary`。
- `text`：透明容器、无描边 + `colPrimary` 内容，固定纯文本，不显示图标（忽略 `contentMode`）。
- 按下：文本形态圆角形变到 `Appearance.rounding.small`（12）；图标形态 `circle` 形变到 `Appearance.rounding.small`，`square`（除 `small` 外）形变到 `squareRadius - 4`；同时显示涟漪与 `StateLayer` 的 pressed 叠加。
- 悬停 / 聚焦 / 按下：由内部 `StateLayer` 叠加，透明度沿用 `Appearance.interaction`（hover 0.08、focus 0.10、press 0.12）；悬停直接读取按钮自身的 `hovered`。
- 选中态（仅 `iconOnly`）：`selected` 别名到 `checked`，取 `true` 时内容色切换为 `colPrimary`（`outlined` / `standard`），图标切换为 `selectedIconName`（若设置）；点击与键盘激活自动切换选中态（`checkable: true`）。
- 禁用：容器色使用 `colOnSurface` @ 0.12（`outlined`、`text`、`standard` 保持透明），`outlined` 描边使用 `colOnSurface` @ 0.12，内容色使用 `colOnSurface` @ 0.38；状态层与涟漪不生效（涟漪色为透明）。

## 配色角色

| 变体 | 容器色 `containerColor` | 内容色 `contentColor` | 状态层 `stateLayerColor` | 涟漪 `rippleColor` |
| --- | --- | --- | --- | --- |
| `filled` | `colPrimary` | `colOnPrimary` | `colOnPrimary` | `colOnPrimary` |
| `tonal` | `colSecondaryContainer` | `colOnSecondaryContainer` | `colOnSecondaryContainer` | `colOnSecondaryContainer` |
| `outlined`（文本形态） | 透明（1px `colOutline` 描边） | `colPrimary` | `colPrimary` | `colPrimary` |
| `outlined`（图标形态） | 透明（1px `colOutline` 描边） | 未选中 `colOnSurfaceVariant` / 选中 `colPrimary` | 同内容色 | `colPrimary` |
| `standard`（图标形态） | 透明 | 未选中 `colOnSurfaceVariant` / 选中 `colPrimary` | 同内容色 | `colPrimary` |
| `text` | 透明 | `colPrimary` | `colPrimary` | `colPrimary` |

`containerColor`、`contentColor`、`stateLayerColor`、`rippleColor`、`outlineColor` 均可直接覆盖；未覆盖时按 `variant`、`contentMode` 与 `selected` 取默认角色。禁用态的容器、描边、内容与涟漪颜色由 `colOnSurface` / 透明派生。

## 内容模式

- `text`（默认）：仅显示文字。
- `iconText`：显示 `iconName` 指定的图标与文字；仅对非 `text` 变体生效。
- `iconOnly`：仅显示图标，控制区为正方形（宽度等于高度）；`text` 变体固定为纯文本，忽略该模式。图标按钮形态支持 `selected`、`selectedIconName`、`shape`、`iconFill`、`iconRotation`。
- 图标是否显示由 `contentMode` 决定，不再根据 `iconName` 是否为空判断。

## 尺寸与圆角

| `size` | 高度 / `iconOnly` 宽度 | 水平内边距 `contentPadding` | 图标尺寸 | `squareRadius` | 字体 token |
| --- | --- | --- | --- | --- | --- |
| `small` | 32 | 16 | 16 | `Appearance.rounding.small` (12) | `Typography.labelLarge` |
| `medium`（默认） | 40 | 24 | 18 | `Appearance.rounding.normal` (17) | `Typography.labelLarge` |
| `large` | 56 | 32 | 24 | `Appearance.rounding.large` (23) | `Typography.titleSmall` |
| `extraLarge` | 96 | 40 | 32 | `Appearance.rounding.extraLarge` (28) | `Typography.titleLarge` |

- 文本形态 `implicitWidth = max(64, 内容行宽 + contentPadding * 2)`；`iconOnly` 形态 `implicitWidth = implicitHeight`（等于尺寸高度），左右内边距为 0。
- `fontSize`、`iconSize` 默认 `-1` 表示跟随尺寸 token；设为正数可独立覆盖字体像素大小和图标尺寸（`iconOnly` 的 `iconSize` 覆盖不改变控制区几何）。
- 圆角：文本形态默认 `height / 2`；按下时形变为 `Appearance.rounding.small`。图标形态按 `shape` 与尺寸 token 决定，详见上文。`StateLayer` 与 `RippleEffect` 的裁剪圆角绑定到表面实际的动画圆角。
- 图标与文字间距：`small` / `medium` / `large` 为 8，`extraLarge` 为 12；仅当图标与文字同时显示时应用。

## 动效

- 圆角：`Appearance.animation.expressiveFastSpatial`（按下 / 释放时形变过渡）。
- 容器色变化：`Appearance.animation.expressiveEffects`。
- 状态层：沿用 `StateLayer` 的 150ms `expressiveFastEffects` 过渡。
- 涟漪：`Appearance.interaction.rippleDuration`（700ms）、`rippleOpacity`（0.22）、`rippleEasing`（`OutCubic`），从 `pressX/pressY`（按下点）向外扩散，受容器圆角裁剪；松手时 `finish()` 缩短剩余动画。

## 公开接口

基于 `QtQuick.Templates.Button`，具备其 `text`、`enabled`、`down`、`hovered`、`checked`、`clicked()`、`toggle()`、`visualFocus` 等能力，另增加：

- `variant: string` — `"filled"`（默认）/ `"tonal"` / `"outlined"` / `"text"` / `"standard"`。
- `shape: string` — `"circle"`（默认）/ `"square"`，仅影响 `iconOnly` 圆角；文本形态恒为胶囊形。
- `contentMode: string` — `"text"`（默认，纯文本）/ `"iconText"`（图标 + 文字）/ `"iconOnly"`（仅图标）；`text` 变体恒为纯文本。
- `size: string` — `"small"` / `"medium"`（默认）/ `"large"` / `"extraLarge"`。
- `iconName: string` — Material Symbols 名称，在 `"iconText"` / `"iconOnly"` 下显示；`iconOnly` 为必填。
- `selected: bool` — `checked` 的别名，仅 `iconOnly` 下可切换（`checkable` 自动为 `true`）。
- `selectedIconName: string` — 选中时替换 `iconName` 的图标名。
- `iconFill: real`、`iconRotation: real` — 传递到 `MaterialSymbol` 的填充与旋转。
- `fontSize: real`、`iconSize: real` — `<= 0` 使用尺寸默认值。
- `containerColor`、`contentColor`、`stateLayerColor`、`rippleColor`、`outlineColor` — 颜色覆盖。
- 只读：`effectiveIconOnly`、`showIcon`、`showLabel`、`effectiveIconName`、`contentPadding`、`contentSpacing`、`effectiveFontSize`、`effectiveIconSize`、`effectiveRadius`、`effectiveContainerColor`、`effectiveContentColor`、`effectiveOutlineColor`、`effectiveRippleColor`、`isSquare` 及 `default*Color` 系列。

注意：与 `QtQuick.Controls` 的 `Button` 同名；同时导入时使用别名（如 `import MD3E.Components as MD3E` 后写 `MD3E.Button`）。

## 依赖

- `MD3E.Color`：`ColorScheme.applyAlpha`（禁用态透明色）。
- `MD3E.Theme`：`Appearance.colors`、`Appearance.rounding`、`Appearance.animation`、`Appearance.interaction`、`Typography`。
- `MD3E.Icons`：`MaterialSymbol`（图标渲染）。
- 内部：`StateLayer`、`RippleEffect`（`RippleEffect` 同时作为公开组件独立文档化）。

## 已知限制

- `iconOnly` 形态下仅渲染图标，不显示 `text`（`text` 仍可作为无障碍名称）；需要图标加文字请使用 `contentMode: "iconText"`。
- `standard` 变体主要面向图标按钮形态；在非图标模式使用时会呈现透明无描边的 `colPrimary` 内容样式。
- 涟漪由按下状态触发；键盘激活时 Qt 会把按下点设为中心，涟漪从按钮中心扩散。
- `highlighted`、`display` 等基类属性不改变视觉，仅保留基类语义。
