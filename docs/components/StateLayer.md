# StateLayer 状态层

[返回组件总览](../components.md) · [StateLayer.qml](../../src/components/StateLayer/StateLayer.qml)

在容器底色与图标、文字之间绘制一层交互反馈。状态由宿主提供，组件不处理输入。

官方依据（Material Design 3）：[状态概览](https://m3.material.io/foundations/interaction/states/overview) · [状态应用](https://m3.material.io/foundations/interaction/states/applying-states) · [状态层](https://m3.material.io/foundations/interaction/states/state-layers)

宿主规范：[Button 规格](https://m3.material.io/components/buttons/specs) · [Button 无障碍](https://m3.material.io/components/buttons/accessibility) · [IconButton 规格](https://m3.material.io/components/icon-buttons/specs) · [IconButton 无障碍](https://m3.material.io/components/icon-buttons/accessibility)

## 用法

在宿主的圆角矩形背景内加入状态层。示例用 `host` 表示支持悬停、键盘焦点和按下的控件，用 `drag` 表示拖动处理器。

```qml
import QtQuick
import QtQuick.Controls.Basic
import MD3E.Theme
import MD3E.Components as M

Button {
    id: host
    text: "状态反馈"
    hoverEnabled: true
    palette.buttonText: Theme.colors.onPrimaryContainer
    DragHandler { id: drag; target: null }

    background: Rectangle {
        implicitWidth: 120
        implicitHeight: 48
        radius: 16
        color: Theme.colors.primaryContainer

        M.StateLayer {
            anchors.fill: parent
            layerRadius: parent.radius
            color: host.palette.buttonText
            hovered: host.hovered
            focused: host.visualFocus
            pressed: host.down
            dragged: drag.active
        }
    }
}
```

只绑定宿主支持的状态。如果用 [RippleEffect](RippleEffect.md) 表示按下，不要再绑定 `pressed`，并在涟漪活动期间隐藏状态层。`Button` 和 `IconButton` 采用这种方式，不传入拖动状态。

## 公开接口

| 输入（默认 `false`） | `activeState` | 颜色覆盖 | 不透明度覆盖 | 默认不透明度 |
| --- | --- | --- | --- | ---: |
| `hovered` | `hovered` | `hoverColor` | `hoverOpacity` | 8% |
| `focused` | `focused` | `focusColor` | `focusOpacity` | 10% |
| `pressed` | `pressed` | `pressedColor` | `pressedOpacity` | 10% |
| `dragged` | `dragged` | `draggedColor` | `draggedOpacity` | 16% |
| 无交互或禁用 | `none` | `color` | 无 | 0% |

- `color` 默认是 `Theme.colors.onSurface`，接入组件时应绑定当前实际内容色。例如 `primary` 容器通常传入 `onPrimary`。各状态颜色默认跟随 `color`，可以分别覆盖。默认不透明度来自 `Appearance.interaction`。
- 官方允许多种交互状态同时存在，但同一表面同一时刻只绘制一层。本项目约定优先级为 **拖动 > 按下 > 聚焦 > 悬停**，不累加不透明度。较高优先级的状态结束后重新按当前输入取值。
- 只读 `activeState` 给出生效状态，`active` 表示是否有交互状态生效。`activeColor` 和 `activeOpacity` 给出目标颜色和不透明度，不代表动画中间帧。`enabled: false` 立即停止动画并清空反馈，不改写宿主输入。

选中是持久状态，不是第五种交互层。宿主依据 `checked` 等状态决定容器色和内容色，再让状态层跟随内容色。

## 尺寸与动效

尺寸单位为 Qt 逻辑像素。状态层没有固定宽高或内边距，由宿主指定覆盖范围。`layerRadius` 默认 0，通常绑定视觉容器的当前圆角。`leftRadius` 和 `rightRadius` 默认跟随 `layerRadius`；可分别覆盖左右两侧的圆角，例如 [连接按钮组](ButtonGroup.md) 的外端与内侧。视觉容器和点击区域可以不同，例如 40 × 40 的圆形状态层位于 48 × 48 的交互区域内。状态层不扩大命中区域，也不裁剪其他内容。

不透明度采用线性过渡。项目沿用悬停、按下、拖动进入和普通离场 15 ms，聚焦进入 45 ms；这是项目选取的时长，不是官网规定的精确值。对应 `Appearance.interaction` 的 `hoverStateLayerDuration`、`pressedStateLayerDuration`、`draggedStateLayerDuration`、`stateLayerFadeOutDuration` 和 `focusStateLayerDuration`。

## 交互与无障碍

状态层不接收鼠标、触摸或键盘事件，不参与 Tab 导航，并通过 `Accessible.ignored` 从辅助技术树中排除。宿主负责无障碍名称、角色、输入处理、焦点环和禁用行为；状态层不能替代键盘焦点环。

## Gallery 与限制

Gallery 的圆角、胶囊和直角色块使用真实 `StateLayer`。可悬停、按下、拖动，或用 Tab 聚焦、空格按下。右侧开关可额外模拟多个输入；各色块下方显示生效状态和目标不透明度。拖动仅演示反馈，不移动色块。

本组件不负责涟漪扩散、阴影、选中配色或宿主形变。仅依赖 Qt Quick 和 `MD3E.Theme`，无需启用可选的 `MD3E.Animation`。
