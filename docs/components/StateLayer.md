# StateLayer 状态层

[组件总览](../components.md) · 官方 [Interaction states](https://m3.material.io/foundations/interaction/states/overview) · [Applying states](https://m3.material.io/foundations/interaction/states/applying-states) · [State layers](https://m3.material.io/foundations/interaction/states/state-layers) · [Compose Ripple API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

![悬停、聚焦、按下和拖动状态层](../screenshots/StateLayer/Variants.png)

`StateLayer` 是本库保留的公开基础组件。Compose M3 当前源码没有同名的独立公开 Composable，而是在 Ripple/Indication 机制中合并实现；本项目根据 Foundations 的状态层令牌提供显式 QML 层，供组件作者和自定义控件复用。

## 用法

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Theme

Rectangle {
    width: 160; height: 56
    radius: 16
    color: Theme.colors.primaryContainer
    M.StateLayer {
        anchors.fill: parent
        layerRadius: parent.radius
        color: Theme.colors.onPrimaryContainer
        hovered: true
    }
    Text {
        anchors.centerIn: parent
        text: qsTr("Hover me")
        color: Theme.colors.onPrimaryContainer
    }
}
```

状态由宿主绑定，StateLayer 不处理鼠标、触摸或键盘。与 [RippleEffect](RippleEffect.md) 组合时，涟漪活动期间应隐藏或停止按下状态层，避免 10% 按下层和涟漪叠加。

## 接口

| 属性 | 默认/说明 |
| --- | --- |
| `hovered`、`focused`、`pressed`、`dragged` | 四个输入状态，默认 `false`。 |
| `color` | 基础内容色，默认 `Theme.colors.onSurface`。四个状态颜色默认跟随它。 |
| `hoverColor`、`focusColor`、`pressedColor`、`draggedColor` | 按状态覆盖内容色。 |
| `hoverOpacity`、`focusOpacity`、`pressedOpacity`、`draggedOpacity` | 默认分别 0.08、0.10、0.10、0.16。 |
| `layerRadius` | 统一圆角；也可用 `leftRadius`、`rightRadius` 或四个角半径分别覆盖。 |
| `activeState`、`active`、`activeColor`、`activeOpacity` | 只读生效状态与目标值。 |

多个输入同时为真时，本实现按 **dragged > pressed > focused > hovered** 选择一层，不叠加不透明度。禁用时立即清除层。`activeOpacity` 是目标值，不代表动画中间帧。

## 尺寸、动效与无障碍

状态层没有固定尺寸或命中区域；通常填充视觉表面，而宿主保留至少 48×48dp 的交互目标。悬停/聚焦/按下/拖动进入与离场使用 `Appearance.interaction` 的主题时长，聚焦和拖动离场可使用独立时长。状态层通过 `Accessible.ignored` 排除，不替代焦点环，也不负责阴影、选中状态或容器颜色。

源码：[StateLayer.qml](../../src/components/StateLayer/StateLayer.qml)。
