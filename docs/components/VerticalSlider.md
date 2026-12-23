# VerticalSlider 垂直滑块

[组件总览](../components.md) · [概览](https://m3.material.io/components/sliders/overview) · [规格](https://m3.material.io/components/sliders/specs) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary#VerticalSlider(androidx.compose.material3.SliderState,kotlin.Function1,androidx.compose.ui.Modifier,kotlin.Boolean,kotlin.Function0,kotlin.Boolean,androidx.compose.material3.SliderColors,androidx.compose.foundation.interaction.MutableInteractionSource,kotlin.Function1,kotlin.Function1)) · [源码](../../src/components/VerticalSlider/VerticalSlider.qml)

沿垂直轨道选择单个数值，适用于亮度、音量等垂直控制场景。与 [Slider](Slider.md) 共享状态、配色、尺寸和轨道/手柄实现。

## 示例

```qml
import QtQuick
import MD3E.Components as M

Item {
    width: 120; height: 240
    M.SliderState { id: st; value: 70; trackRange: Qt.point(0, 100) }
    M.VerticalSlider {
        anchors.centerIn: parent
        height: 200
        topToBottom: false
        state: st
        Accessible.name: "主灯亮度"
    }
}
```

## 接口与行为

| 属性或事件 | 默认值与用法 |
| --- | --- |
| `state` | 必填，[SliderState](SliderState.md) |
| `topToBottom` | 默认 `true`，从上到下递增；设为 `false` 时底部为最小值 |
| 其余属性与事件 | 与 [Slider](Slider.md) 相同，支持 `sliderSize`、`colors`、`showValueIndicator`、`thumb`、`track`、`onValueChange`、`onValueChangeFinished` |

- 垂直轨道宽度与手柄宽度随 `sliderSize` 对应 16–96 dp 轨道与 44–108 dp 手柄，静止手柄厚 4 dp、按压/聚焦收窄至 2 dp。
- 键盘 Up / Down 与 PageUp / PageDown 按 `topToBottom` 方向增减，Home / End 跳至区间起点和终点。

## 已确认的 Qt 适配差异

- Compose `VerticalSlider` 的 `topToBottom` 默认值为 `true`，而 M3 指南明确说明“Vertical slider. Zero is at the bottom.”；本组件与 Compose Material 3 1.5.0 的默认值一致。Gallery 的亮度、色温示例显式设置 `topToBottom: false`。
