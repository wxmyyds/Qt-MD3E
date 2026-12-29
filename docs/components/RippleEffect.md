# RippleEffect 涟漪

[组件总览](../components.md) · 官方 [Interaction states](https://m3.material.io/foundations/interaction/states/overview) · [State layers](https://m3.material.io/foundations/interaction/states/state-layers) · [Compose Ripple](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

![有界与无界 RippleEffect](../screenshots/RippleEffect/Variants.png)

`RippleEffect` 是本库保留的公开基础组件。Compose M3 当前 API 通过 `ripple()` Indication 工厂提供涟漪，并没有同名独立 QML 组件；这里用显式生命周期和 Canvas 绘制方便 Qt 组件组合。

## 用法

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Theme

Rectangle {
    width: 200; height: 64
    radius: 16
    color: Theme.colors.primaryContainer
    M.RippleEffect {
        id: ripple
        anchors.fill: parent
        color: Theme.colors.onPrimaryContainer
        shapeRadius: parent.radius
        bounded: true
    }
    MouseArea {
        anchors.fill: parent
        onPressed: mouse => ripple.startAt(mouse.x, mouse.y)
        onReleased: ripple.finish()
        onCanceled: ripple.clear()
    }
}
```

`startAt(x, y)` 使用组件局部坐标开始一圈涟漪；`finish()` 在释放时进入淡出；`clear()` 立即清除。组件不会自动监听宿主输入，宿主也可以把键盘激活映射为从中心开始的 `startAt(width / 2, height / 2)`。

## 接口

| 属性 | 默认值与说明 |
| --- | --- |
| `color` | 默认 `Theme.colors.onSurface`；应绑定实际文字/图标内容色。 |
| `effectOpacity` | 默认 0.10，表示峰值不透明度。 |
| `bounded` | 默认 `true`；有界时按四角轮廓裁剪，无界时 Canvas 随目标直径扩展。 |
| `radius` | 默认按对角线计算，有界时加主题 padding；可指定非负有限半径。 |
| `shapeRadius` | 统一裁剪圆角；`leftRadius`、`rightRadius` 及四个角属性可分别覆盖。 |
| `startRadiusFactor` | 默认 0.30，控制按下时的初始半径。 |
| `fadeInDuration`、`expandDuration`、`fadeOutDuration` | 默认来自 `Appearance.interaction`，分别控制淡入、扩散和淡出。 |
| `active`、`progress`、`alpha` | 只读生命周期、扩散进度和淡入淡出系数。 |
| `centerX`、`centerY`、`currentRadius`、`targetDiameter` | 只读当前几何。 |

## 动效、互斥和无障碍

有界涟漪从按下点向表面中心移动并扩散；无界涟漪始终以中心为圆心。扩散使用 `Appearance.curves.fastOutSlowIn`，淡入/淡出为线性阶段；长按时在释放前保持当前涟漪。禁用会立即清空反馈，重新启用不会恢复旧动画。组件只处理一圈并发涟漪。`startAt()` 同步创建绘制用的 Canvas 和动画，扩散或淡出期间再次按下会复用它们并从新位置开始；淡出完成、禁用或 `clear()` 时释放，未触发的涟漪不保留画布。

涟漪不接收焦点、不扩大命中区域，并通过 `Accessible.ignored` 排除。宿主必须提供至少 48×48dp 的交互目标、无障碍名称、角色和键盘焦点环。涟漪不是焦点环，也不是状态层；通常与 [StateLayer](StateLayer.md) 互斥地显示按下状态。

源码：[RippleEffect.qml](../../src/components/RippleEffect/RippleEffect.qml)。
