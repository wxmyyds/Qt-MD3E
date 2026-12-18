# RippleEffect

`MD3E.Components` — 可复用的涟漪反馈组件，在裁剪后的表面上从指定点扩散圆形水波，用于按钮等可按下表面。

来源：迁移自 quickshell `Widgets/common/RippleEffect.qml`，改用 `MD3E.Theme` 的 `Appearance.interaction` 动效 token，并修正了释放时无法缩短动画、禁用态仍可触发的问题。

## 外观与视觉状态

- 未激活（`active == false`）：画布不可见，不绘制任何内容。
- 激活：以 `color` 绘制一个圆形，圆心为 `startAt()` 传入的坐标，半径从 0 扩散到 `targetDiameter / 2`。
- 不透明度随进度线性衰减：`effectOpacity * (1 - progress)`，即开始最明显、结束时完全消失。
- 绘制区域被 `shapeRadius` 指定的圆角矩形裁剪，保证涟漪不溢出宿主表面。

## 配色角色

| 属性 | 默认值 | 说明 |
| --- | --- | --- |
| `color` | `Appearance.colors.colOnSurface` | 涟漪填充色 |

调用方通常传入与内容色一致的颜色（如 `colOnPrimary`）。可通过主题覆盖或直接赋值修改。

## 尺寸与圆角

- 组件本身使用 `anchors.fill` 铺满宿主表面，无固定尺寸。
- `shapeRadius` 默认 `0`（直角裁剪）；实际裁剪半径取 `min(shapeRadius, width / 2, height / 2)`。
- `targetDiameter` 在 `startAt()` 时按 `sqrt(width² + height²) * 2.2` 计算，保证覆盖整个表面。

## 动效

| 属性 | 默认值 | 说明 |
| --- | --- | --- |
| `duration` | `Appearance.interaction.rippleDuration`（700ms） | 完整扩散时长 |
| `easingType` | `Appearance.interaction.rippleEasing`（`OutCubic`） | 扩散缓动 |
| `effectOpacity` | `Appearance.interaction.rippleOpacity`（0.22） | 初始不透明度 |

- `startAt(x, y)`：从 `(x, y)` 开始完整扩散。
- `finish()`：在动画进行中调用时，从当前进度继续到结束，但时长缩短为剩余的 30%（最少 80ms），实现松手后快速收尾；动画未运行时不做任何事。
- `clear()`：立即停止并复位。
- 禁用（`enabled: false`）时 `startAt()` 不生效，且会清除正在进行的涟漪。

## 公开接口

只读属性：

- `active: bool` — 是否有涟漪正在显示。
- `centerX: real`、`centerY: real` — 当前圆心。
- `progress: real` — 当前扩散进度（0–1）。

可写属性：

- `color: color`
- `effectOpacity: real`、`duration: int`、`easingType: int`
- `shapeRadius: real`、`targetDiameter: real`
- `enabled: bool`（继承自 `Item`）

方法：

- `startAt(x, y)`
- `finish()`
- `clear()`

## 依赖

- `MD3E.Theme`：`Appearance.colors`、`Appearance.interaction`。
- `QtQuick`：`Item`、`Canvas`、`NumberAnimation`。

## 已知限制

- 涟漪基于 `Canvas` 立即模式绘制，极高频连续触发时会重复绘制，但每次 `startAt()` 会先清除上一个涟漪，不叠加。
- 只负责视觉反馈，不处理鼠标事件；按压状态由宿主控件（如 `Button`）维护并调用 `startAt()` / `finish()`。
