# RangeSlider 区间滑块

[组件总览](../components.md) · [概览](https://m3.material.io/components/sliders/overview) · [规格](https://m3.material.io/components/sliders/specs) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary#RangeSlider(androidx.compose.material3.RangeSliderState,kotlin.Function1,androidx.compose.ui.Modifier,kotlin.Boolean,kotlin.Function0,androidx.compose.material3.SliderColors,androidx.compose.foundation.interaction.MutableInteractionSource,androidx.compose.foundation.interaction.MutableInteractionSource,kotlin.Function1,kotlin.Function1,kotlin.Function1)) · [源码](../../src/components/RangeSlider/RangeSlider.qml)

在一条水平轨道上通过起止两个手柄选择数值范围，两个手柄互相约束且不可交叉。按 M3 指南仅提供水平方向。

## 示例

```qml
import QtQuick
import MD3E.Components as M

Item {
    width: 340; height: 96
    M.RangeSliderState { id: st; startValue: 20; endValue: 80; trackRange: Qt.point(0, 100) }
    M.RangeSlider {
        anchors.centerIn: parent
        width: 280
        state: st
        showValueIndicator: true
        Accessible.name: "价格区间"
    }
}
```

## 接口

| 属性或事件 | 默认值与用法 |
| --- | --- |
| `state` | 必填，[RangeSliderState](RangeSliderState.md) |
| `enabled` | `true`；禁用时两手柄均不可交互 |
| `sliderSize` | 默认 `M.SliderDefaults.XSmall`；支持五档尺寸 |
| `colors` | `M.SliderDefaults.Colors` |
| `showValueIndicator` | `false`；同一时间仅在当前交互或聚焦的一个手柄上方显示气泡 |
| `valueFormatter` | 可选 `function(value)`；格式化气泡数值 |
| `startThumbInteractionSource`、`endThumbInteractionSource` | 可选 `QtObject`，分别观察起止手柄交互状态 |
| `startThumb`、`endThumb`、`track` | 可选 `Component` 自定义插槽 |
| `onValueChange(startValue, endValue)` | 任一手柄数值变化时触发 |
| `onValueChangeFinished()` | 拖动结束或按键调整完成后触发 |

## 交互与无障碍

- 点击轨道时自动选择距离更近的手柄；手柄重叠时按拖动方向拆开；拖动或程序赋值时保证 `trackRange.x <= startValue <= endValue <= trackRange.y`。
- 起止手柄各自作为独立 `Accessible.Slider` 焦点节点参与 Tab 导航，并分别支持无障碍增减操作；起点手柄 Home / End 对应 `[trackRange.x, endValue]`，终点手柄 Home / End 对应 `[startValue, trackRange.y]`。
- 区间滑块按规范不显示内嵌图标；两端未激活轨道保留终点止点以维持 3:1 对比度。
