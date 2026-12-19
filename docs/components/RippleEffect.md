# RippleEffect

`MD3E.Components` — 可复用的 Material 3 有界涟漪反馈组件，在裁剪后的表面上从按下点扩散圆形水波，用于按钮等可按下表面。

## 外观与视觉状态

- 未激活（`active == false`）：画布不可见，不绘制任何内容。
- 按下：以 `color` 绘制圆形涟漪，从按下点 `startAt(x, y)` 的坐标出发，初始半径为 `max(width, height) * 0.3`。
- 扩散：在 `expandDuration`（225ms）内以 FastOutSlowIn（cubic-bezier `0.4, 0, 0.2, 1`）扩散到 `sqrt(width² + height²) / 2 + 10`，同时圆心从按下点线性移动到表面中心。
- 不透明度：75ms 线性淡入到 `effectOpacity`（默认 0.10，即按下状态不透明度）；松手调用 `finish()` 后，在扩散阶段完成（`max(225ms, 松手时刻)`）时开始 150ms 线性淡出。
- 绘制区域被 `shapeRadius` 指定的圆角矩形裁剪，保证涟漪不溢出宿主表面。

## 配色角色

| 属性 | 默认值 | 说明 |
| --- | --- | --- |
| `color` | `Appearance.colors.colOnSurface` | 涟漪填充色，调用方通常传入当前内容色 |

调用方通常传入与内容色一致的颜色（如 `colOnPrimary`）。可通过主题覆盖或直接赋值修改。

## 尺寸与圆角

- 组件本身使用 `anchors.fill` 铺满宿主表面，无固定尺寸。
- `shapeRadius` 默认 `0`（直角裁剪）；实际裁剪半径取 `min(shapeRadius, width / 2, height / 2)`。
- `targetDiameter` 在 `startAt()` 时按 `sqrt(width² + height²) + 20` 计算，保证覆盖整个表面。

## 动效

| 属性 | 默认值 | 说明 |
| --- | --- | --- |
| `fadeInDuration` | `Appearance.interaction.rippleFadeInDuration`（75ms） | 淡入时长 |
| `expandDuration` | `Appearance.interaction.rippleExpandDuration`（225ms） | 从初始半径扩散到目标半径的时长 |
| `fadeOutDuration` | `Appearance.interaction.rippleFadeOutDuration`（150ms） | 松手后的淡出时长 |
| `startRadiusFactor` | `Appearance.interaction.rippleStartRadiusFactor`（0.30） | 初始半径 = `max(width, height) * factor` |
| `effectOpacity` | `Appearance.interaction.rippleOpacity`（0.10） | 涟漪峰值不透明度 |

- `startAt(x, y)`：在 `(x, y)` 开始涟漪；若已有涟漪会先清除。
- `finish()`：标记松手时刻；淡出在扩散阶段结束后开始，若松手时已扩散完成则立即开始淡出。重复调用无效。
- `clear()`：立即停止并复位。
- 禁用（`enabled: false`）时 `startAt()` 不生效，且会清除正在进行的涟漪。

## 公开接口

只读属性：

- `active: bool` — 是否正在显示。
- `centerX: real`、`centerY: real` — 当前圆心；扩散过程中从按下点移动到中心。
- `progress: real` — 扩散进度（0–1）。
- `radius: real` — 当前涟漪半径。
- `alpha: real` — 当前淡入 / 淡出系数（0–1）。

可写属性：

- `color: color`
- `fadeInDuration: int`、`expandDuration: int`、`fadeOutDuration: int`
- `startRadiusFactor: real`、`effectOpacity: real`
- `shapeRadius: real`、`targetDiameter: real`
- `enabled: bool`（继承自 `Item`）

方法：

- `startAt(x, y)`
- `finish()`
- `clear()`

## 依赖

- `MD3E.Theme`：`Appearance.colors`、`Appearance.interaction`。
- `QtQuick`：`Item`、`Canvas`、`Timer`。

## 已知限制

- 涟漪基于 `Canvas` 立即模式绘制，极高频连续触发时会重复绘制，但每次 `startAt()` 会先清除上一个涟漪，不叠加。
- 只负责视觉反馈，不处理鼠标事件；按压状态由宿主控件（如 `Button`）维护并调用 `startAt()` / `finish()`。
- 仅实现有界涟漪，不实现无界涟漪、拖动（drag）或跨组件贯通的按压组。
