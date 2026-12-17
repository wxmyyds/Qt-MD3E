# StateLayer

`MD3E.Components` — 交互表面状态层，负责 hover / focus / press / selected 四种状态的色调叠加与过渡动画。

来源：迁移自 quickshell `Widgets/common/StateLayer.qml`，去除 `qs.Common` 依赖，改用 `MD3E.Theme` 的 `Appearance.interaction` 与 `Appearance.animation` token。

## 外观与视觉状态

`StateLayer` 本身是一个透明 `Item`，内部单个 `Rectangle` 填充当前激活状态的颜色并铺满父级：

- 未激活（`active == false`）：覆盖层 `opacity: 0`，完全不可见。
- hover：以 `hoverColor` 叠加 `hoverOpacity` 默认不透明度（`0.08`）。
- focus：以 `focusColor` 叠加 `focusOpacity`（`0.10`）。
- pressed：以 `pressedColor` 叠加 `pressedOpacity`（`0.12`）。
- selected（需 `selectedEnabled: true` 且 `selected: true`）：以 `selectedColor` 叠加 `selectedOpacity`（`0.10`）。

状态优先级：`pressed` > `hovered` > `focused` > `selected`。组件禁用（`enabled: false`）时 `active` 恒为 `false`。

## 配色角色

| 属性 | 默认值 | 说明 |
| --- | --- | --- |
| `color` | `Appearance.colors.colOnSurface` | 所有状态颜色与透明度的基准值 |
| `hoverColor` | `root.color` | 悬停覆盖色 |
| `focusColor` | `root.color` | 聚焦覆盖色 |
| `pressedColor` | `root.color` | 按下覆盖色 |
| `selectedColor` | `root.color` | 选中覆盖色 |

每个状态颜色都可独立覆盖，未覆盖时跟随 `color`。默认颜色角色为 `colOnSurface`，也可通过主题覆盖（`Theme.setRole`）或组件属性调整。

## 尺寸与圆角

- 通过 `Layout.fillWidth` / `anchors.fill` 适配宿主表面尺寸。
- `layerRadius` 默认为 `0`；调用方传入与表面一致的圆角（如 `Appearance.rounding.small`、`Appearance.rounding.full`）以裁剪覆盖层。
- 透明度与持续时间取 `Appearance.interaction`：
  - `hoverStateLayerOpacity = 0.08`
  - `focusStateLayerOpacity = 0.10`
  - `pressedStateLayerOpacity = 0.12`
  - `selectedStateLayerOpacity = 0.10`

## 动效

覆盖层 `opacity` 变化使用 `Appearance.interaction.stateLayerTransitionDuration`（150ms）与 `Appearance.animation.expressiveFastEffects` 曲线（`Easing.BezierSpline`）。

## 公开接口

只读属性：

- `active: bool` — 当前是否有任一状态生效。
- `activeColor: color` — 当前生效颜色；未激活时为 `color`。
- `activeOpacity: real` — 当前生效不透明度；未激活时为 `0`。

可写属性：

- `hovered`、`focused`、`pressed`、`selected`、`selectedEnabled`（`bool`）
- `color`、`hoverColor`、`focusColor`、`pressedColor`、`selectedColor`（`color`）
- `hoverOpacity`、`focusOpacity`、`pressedOpacity`、`selectedOpacity`（`real`）
- `layerRadius`（`real`）

## 依赖

- `MD3E.Theme`：`Appearance.colors`、`Appearance.interaction`、`Appearance.animation`。
- `QtQuick`：`Item`、`Rectangle`、`Behavior`、`NumberAnimation`。

## 已知限制

- 仅实现状态层与过渡；涟漪由后续的 `RippleEffect` / 按钮类组件负责。
- 状态层没有自己的鼠标/焦点事件处理，需由宿主控件维护状态标志。
