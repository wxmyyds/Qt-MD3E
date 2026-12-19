# StateLayer 状态层

依据 Material Design 3 的[状态概览](https://m3.material.io/foundations/interaction/states/overview)、[状态应用指南](https://m3.material.io/foundations/interaction/states/applying-states)和[状态层规格](https://m3.material.io/foundations/interaction/states/state-layers)。`MD3E.Components.StateLayer` 只绘制交互反馈，位于容器底色与图标、文字之间，不是独立控件。

## 接入宿主

```qml
StateLayer {
    anchors.fill: parent
    layerRadius: parent.radius
    color: host.contentColor
    hovered: host.hovered
    focused: host.visualFocus
    pressed: host.down
    dragged: drag.active
}
```

示例假设宿主有 `contentColor`、`hovered`、`visualFocus` 和 `down`，并通过 `drag` 识别拖动。只传入宿主支持的状态。若宿主用涟漪表示按下，**不要再传 `pressed`**，涟漪活动期间隐藏状态层。[Button](Button.md) 和 [IconButton](IconButton.md) 采用这一方式，不接受拖动状态。

## 外观、配色和接口

| 输入（默认 `false`） | `activeState` | 颜色覆盖 | 透明度覆盖 | 官方默认值 |
| --- | --- | --- | --- | ---: |
| `hovered` | `hovered` | `hoverColor` | `hoverOpacity` | 8% |
| `focused` | `focused` | `focusColor` | `focusOpacity` | 10% |
| `pressed` | `pressed` | `pressedColor` | `pressedOpacity` | 10% |
| `dragged` | `dragged` | `draggedColor` | `draggedOpacity` | 16% |
| 无交互或禁用 | `none` | `color` | 无 | 0% |

- `color` 默认是 `Theme.colors.onSurface`，接入组件时应绑定当前实际内容色。例如 `primary` 容器通常传入 `onPrimary`。各状态颜色默认跟随 `color`，可以分别覆盖。默认透明度来自 `Appearance.interaction`。
- 官方允许多种交互状态同时存在，但同一表面同一时刻只绘制一层。本项目约定优先级为 **拖动 > 按下 > 聚焦 > 悬停**，不累加透明度。较高优先级的状态结束后重新按当前输入取值。
- 只读 `activeState` 给出生效状态，`active` 表示是否有交互状态生效。`activeColor` 和 `activeOpacity` 给出目标颜色和不透明度，不代表动画中间帧。`enabled: false` 立即停止动画并清空反馈，不改写宿主输入。
- 选中不是第五种状态层。旧选中层接口和令牌已删除。迁移时由宿主依据 `checked` 等持久状态决定容器和内容颜色，再让状态层跟随内容色。这样选中后仍可独立表达悬停或聚焦。

## 尺寸与动效

状态层没有固定宽高或内边距，由宿主指定覆盖范围。`layerRadius` 默认 0，通常绑定视觉容器的当前圆角。`leftRadius` 和 `rightRadius` 默认跟随 `layerRadius`；可分别覆盖左右两侧的圆角，例如 [连接按钮组](ButtonGroup.md) 的外端与内侧。视觉容器和点击区域可以不同，例如 40 × 40 的圆形状态层位于 48 × 48 的交互区域内。状态层不扩大命中区域，也不裁剪其他内容。

透明度采用线性过渡。项目沿用悬停、按下、拖动进入和普通离场 15 ms，聚焦进入 45 ms；这是项目选取的时长，不是官网规定的精确值。对应 `Appearance.interaction` 的 `hoverStateLayerDuration`、`pressedStateLayerDuration`、`draggedStateLayerDuration`、`stateLayerFadeOutDuration` 和 `focusStateLayerDuration`。

## 输入、无障碍和限制

- 状态层不接收鼠标、触摸或键盘事件，不参与 Tab 导航，并通过 `Accessible.ignored` 从辅助技术树中排除。宿主负责可访问名称、角色、输入处理、焦点环和禁用行为；状态层不能替代键盘焦点环。
- Gallery 的圆角、胶囊和直角色块使用真实 `StateLayer`。可悬停、按下、拖动，或用 Tab 聚焦、空格按下。右侧开关可额外模拟多个输入；各色块下方显示生效状态和目标透明度。拖动仅演示反馈，不移动色块。
- 本组件不负责涟漪扩散、阴影、选中配色或宿主形变。仅依赖 Qt Quick 和 `MD3E.Theme`，无需启用可选的 `MD3E.Animation`。
