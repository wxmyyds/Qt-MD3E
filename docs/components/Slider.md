# Slider 水平滑块

[组件总览](../components.md) · [概览](https://m3.material.io/components/sliders/overview) · [指南](https://m3.material.io/components/sliders/guidelines) · [规格](https://m3.material.io/components/sliders/specs) · [无障碍](https://m3.material.io/components/sliders/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary#Slider(androidx.compose.material3.SliderState,kotlin.Function1,androidx.compose.ui.Modifier,kotlin.Boolean,kotlin.Function0,androidx.compose.material3.SliderColors,androidx.compose.foundation.interaction.MutableInteractionSource,kotlin.Function1,kotlin.Function1)) · [源码](../../src/components/Slider/Slider.qml)

沿水平轨道连续或按步进刻度选择单个数值，支持标准轨道、居中轨道、五档 Expressive 尺寸、内嵌图标和可选数值提示气泡。需要垂直方向时使用 [VerticalSlider](VerticalSlider.md)，需要双端区间选择时使用 [RangeSlider](RangeSlider.md)。

## 示例

```qml
import QtQuick
import MD3E.Components as M

Item {
    width: 320; height: 96
    M.SliderState { id: st; value: 60; trackRange: Qt.point(0, 100) }
    M.Slider {
        anchors.centerIn: parent
        width: 260
        state: st
        showValueIndicator: true
        Accessible.name: "媒体音量"
    }
}
```

## 接口

| 属性或事件 | 默认值与用法 |
| --- | --- |
| `state` | 必填，[SliderState](SliderState.md)，管理当前值、区间、步进数和拖动状态 |
| `enabled` | `true`；为 `false` 时忽略指针与键盘输入，隐藏焦点环并应用禁用配色 |
| `sliderSize` | 默认 `M.SliderDefaults.XSmall`；可选 `XSmall` / `Small` / `Medium` / `Large` / `XLarge` |
| `colors` | `M.SliderDefaults.Colors`；控制手柄、激活/未激活轨道、刻度与禁用配色 |
| `showValueIndicator` | `false`；为 `true` 时在按下、拖拽或键盘聚焦手柄时于手柄上方显示数值气泡 |
| `valueFormatter` | 可选 `function(value)`；自定义数值气泡文本，默认保留离散档位小数，连续值显示至一位小数 |
| `interactionSource` | 可选 `QtObject`；同步 `hovered`、`focused`、`pressed` 状态 |
| `thumb` | 可选 `Component`；自定义手柄，默认使用 [SliderDefaults.Thumb](SliderDefaults.md) |
| `track` | 可选 `Component`；自定义轨道，默认 `SliderDefaults.Track`，可替换为 `SliderDefaults.CenteredTrack` |
| `onValueChange(value)` | 用户点击、拖动或按键改变数值时触发 |
| `onValueChangeFinished()` | 指针松开或按键完成一次调整后触发 |

## 外观、规格与交互

- **五档尺寸（来自 [Appearance.slider](../../src/theme/Appearance.qml)）**：轨道厚 16 / 24 / 40 / 56 / 96 dp，手柄高 44 / 44 / 52 / 68 / 108 dp，外端圆角 8 / 8 / 12 / 16 / 28 dp，内端靠手柄圆角 2 dp，手柄与轨道间隙 6 dp（键盘聚焦时扩至 8 dp）。触控高度不少于 48 dp。
- **手柄与状态**：静止厚 4 dp，按下、拖动或键盘聚焦时平滑收窄至 2 dp（`expressiveFastEffects` 150 ms）；手柄与轨道默认无投影。悬停显示手型光标。鼠标按下、拖动和释放均不显示键盘焦点环；按方向键可恢复键盘焦点环。
- **颜色角色**：手柄与激活轨道使用 `primary`，未激活轨道使用 `secondaryContainer`，激活刻度 `onPrimary`，未激活刻度与终点止点 `onSecondaryContainer`；禁用时手柄与激活轨道 38% `onSurface`、未激活轨道 12% `onSurface`、禁用激活刻度 `inverseOnSurface`。数值气泡使用 `inverseSurface` 底色和 `inverseOnSurface` `LabelLarge` 文字。
- **内嵌图标**：仅在 `Medium` / `Large` / `XLarge` 的标准轨道上通过 `SliderDefaults.Track.insetIcon` 显示（尺寸 24 / 24 / 32 dp，内边距 6 / 6 / 8 dp）；当激活段空间不足时自动移至未激活段。`XSmall` / `Small`、居中轨道和区间滑块不显示内嵌图标。
- **键盘与无障碍**：焦点节点的 `Accessible.role` 为 `Accessible.Slider`，提供当前值和增减操作。Tab 聚焦手柄并显示 `secondary` 3 dp 焦点环（间隔 2 dp）；左右/上下方向键按 1 步（连续滑块按 1%）增减，空格或 Shift 配合方向键、PageUp / PageDown 大步调整（连续模式为 10%，离散模式为总间隔数的十分之一向下取整，最少 1 档、最多 10 档），Home / End 跳至最小值或最大值。开启 `LayoutMirroring.enabled` 时轨道绘制、指针拖拽和左右方向键自动镜像。

## 已确认的 Qt 适配差异

- 相比 Compose 1.5.0 仅提供默认 XS 预设且无内置数值气泡，Qt 版本按 M3 Expressive 规范增加了 `sliderSize`、`showValueIndicator`、`valueFormatter` 与 `SliderDefaults.Track.insetIcon`，默认关闭以保持与官方默认外观一致。
- 回调 `onValueChange` / `onValueChangeFinished` 映射为 QML 信号 `valueChange` / `valueChangeFinished`；内容插槽 `thumb` / `track` 映射为 `Component` 属性。
