# RippleEffect 涟漪

[返回组件总览](../components.md) · [RippleEffect.qml](../../src/components/RippleEffect/RippleEffect.qml)

在容器底色与内容之间绘制一次按下反馈。默认从按下点向表面中心扩散，长按时保持，释放后淡出。

官方依据（Material Design 3）：[状态概览](https://m3.material.io/foundations/interaction/states/overview) · [状态应用](https://m3.material.io/foundations/interaction/states/applying-states) · [状态层](https://m3.material.io/foundations/interaction/states/state-layers)

宿主规范：[Button 规格](https://m3.material.io/components/buttons/specs) · [Button 无障碍](https://m3.material.io/components/buttons/accessibility) · [IconButton 规格](https://m3.material.io/components/icon-buttons/specs) · [IconButton 无障碍](https://m3.material.io/components/icon-buttons/accessibility)

## 用法

示例将涟漪放在 Qt Quick Controls 按钮的圆角背景内。`pressX`、`pressY` 为宿主局部坐标，须先映射到涟漪表面。

```qml
import QtQuick
import QtQuick.Controls.Basic
import MD3E.Theme
import MD3E.Components as M

Button {
    id: host
    text: "按下试试"
    hoverEnabled: true
    palette.buttonText: Theme.colors.onPrimaryContainer

    background: Rectangle {
        implicitWidth: 120
        implicitHeight: 48
        radius: 16
        color: Theme.colors.primaryContainer

        M.RippleEffect {
            id: ripple
            anchors.fill: parent
            color: host.palette.buttonText
            shapeRadius: parent.radius
            enabled: host.enabled && host.visible

            Connections {
                target: host
                function onDownChanged() {
                    if (host.down) {
                        const p = ripple.mapFromItem(host, host.pressX, host.pressY)
                        ripple.startAt(Math.max(0, Math.min(p.x, ripple.width)),
                                       Math.max(0, Math.min(p.y, ripple.height)))
                    } else {
                        ripple.finish()
                    }
                }
            }
        }
    }
}
```

## 公开接口

| 属性 | 默认值 | 说明 |
| --- | --- | --- |
| `color: color` | `Theme.colors.onSurface` | 通常传入文字或图标的实际颜色，例如 `primary` 容器上的 `onPrimary`。 |
| `effectOpacity: real` | 0.10 | 峰值不透明度，绘制时再乘 `alpha` 和颜色自身的不透明度。 |
| `bounded: bool` | `true` | 有界时按表面轮廓裁剪；无界时从中心扩散，不受本组件矩形限制，祖先的裁剪仍有效。 |
| `radius: real` | 自动 | 目标半径，默认是对角线的一半，有界时再加 10 dp。可按实例指定非负有限值，区别于裁剪圆角。 |
| `shapeRadius: real` | 0 | 裁剪圆角，限制在 0 到短边的一半之间。 |
| `leftRadius: real`、`rightRadius: real` | `shapeRadius` | 分别覆盖左右两侧的裁剪圆角，限制同上。用于匹配 [连接按钮组](ButtonGroup.md) 的非对称轮廓。 |
| `startRadiusFactor: real` | 0.30 | 初始半径为当前长边乘该系数。 |
| `fadeInDuration: int` | 75 ms | 线性淡入。 |
| `expandDuration: int` | 225 ms | 半径使用 `Appearance.curves.fastOutSlowIn`，即 `cubic-bezier(0.4, 0, 0.2, 1)`。 |
| `fadeOutDuration: int` | 150 ms | 线性淡出。 |
| `enabled: bool` | 继承 `Item` | 宿主禁用时同时禁用反馈。 |

默认时长、强度、初始半径系数和额外覆盖半径来自 `Appearance.interaction`。时长为 0 表示立即完成对应阶段。建议在触发前配置时长。

### 只读状态

- `active: bool`：从开始到淡出结束（包括长按保持期间）为真。
- `progress: real`：线性扩散进度，范围 0～1；`alpha: real`：当前淡入或淡出系数，范围 0～1。
- `centerX`、`centerY`、`currentRadius`（`real`）：当前圆心和半径。调整尺寸不会重启动画；计算保留原始按下点和当前进度，并使用新的表面中心、长边与对角线。
- `targetDiameter: real`：活动时为目标半径 `radius` 的两倍，空闲时为 0。`Appearance.interaction.rippleRadiusPadding` 默认为 10 个 Qt 逻辑像素。

## 生命周期与动效

| 阶段 | 行为 |
| --- | --- |
| 空闲 | 不绘制，`active` 为 `false`。 |
| `startAt(x, y)` | 使用组件局部坐标。替换上一次反馈，淡入与扩散同时开始。 |
| 扩散 | 有界圆心从按下点线性移向当前表面中心，无界圆心始终在中心，半径按 FastOutSlowIn 曲线扩展。 |
| 长按 | 淡入和扩散完成后保持当前画面，不再逐帧请求重绘。尺寸、圆角、颜色变化时仍更新。 |
| `finish()` | 扩散完成后开始淡出；若已完成则立即淡出。即使淡入未结束，也从当前 `alpha` 开始，不跳到 1。重复调用无效。 |
| `clear()` 或禁用 | 立即停止动画并复位。禁用期间不接受 `startAt()`，重新启用不会恢复旧反馈。 |

涟漪通常使用内容色，峰值不透明度默认 10%。上述动画时长、曲线和半径计算是项目选择，并非 Material 官网规定的精确数值。

## 交互与无障碍

- 用 `anchors.fill` 贴合视觉容器，不要扩大到容器之外的透明命中区。宿主负责至少 48 × 48 的按钮交互区域、无障碍名称、角色、Tab 导航和焦点环。涟漪自身不参与键盘导航，通过 `Accessible.ignored` 排除装饰节点。
- 鼠标或触控按下时，宿主将坐标映射到视觉容器，调用 `ripple.startAt(x, y)`；空格、Return 或数字键盘 Enter 激活时从容器中心开始。释放或取消时调用 `ripple.finish()`。若要立即移除反馈则调用 `ripple.clear()`。
- [Button](Button.md) 和 [IconButton](IconButton.md) 将涟漪颜色默认绑定到实际内容色，允许单独覆盖 `rippleColor`。当 `ripple.active` 为真时隐藏 [StateLayer](StateLayer.md)，避免与悬停、聚焦或按下层叠加。[Menu](Menu.md) 的指针按压也遵循这一互斥规则。选中配色、圆角形变和键盘焦点环仍由宿主控制。

## Gallery 与限制

Gallery 的「涟漪」页支持点按、长按、键盘触发、四倍慢放、有界与无界、胶囊圆角和禁用。可在扩散时调整窗口宽度，观察半径和不透明度。

同一实例只处理一圈涟漪，不提供并发波纹或拖动反馈。使用 Qt Quick 原生动画和 Canvas 裁剪，几何变化仍需绘制画布；仅不透明度变化时由画布项合成。无需可选的 `MD3E.Animation` 模块。
