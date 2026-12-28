# Slider 水平滑块

[组件总览](../components.md) · [SliderState](SliderState.md) · [SliderDefaults](SliderDefaults.md) · [SliderColors](SliderColors.md) · [截图](../screenshots/Slider/Variants.png)

官方依据：[Sliders Overview](https://m3.material.io/components/sliders/overview) · [Guidelines](https://m3.material.io/components/sliders/guidelines) · [Specs](https://m3.material.io/components/sliders/specs) · [Accessibility](https://m3.material.io/components/sliders/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

`Slider` 使用必填的 [SliderState](SliderState.md) 选择一个值。范围和步进由状态对象保存，用户变更通过 QML 信号通知。

![Slider、RangeSlider 与 VerticalSlider](../screenshots/Slider/Variants.png)

```qml
import QtQuick
import MD3E.Components as M

M.Slider {
    width: 320
    state: M.SliderState { value: 60; trackRange: Qt.point(0, 100) }
    sliderSize: M.SliderDefaults.Medium
    onValueChange: value => console.log(value)
    onValueChangeFinished: console.log("settled")
    Accessible.name: "Brightness"
}
```

## 接口

`state` 必填；`enabled` 默认 true；`sliderSize` 为 `XSmall`、`Small`、`Medium`、`Large` 或 `XLarge`；`colors` 默认为新的 `SliderColors`；`showValueIndicator` 默认 false；`valueFormatter` 可选。`thumb` 与 `track` 是可选 Component 插槽，默认分别使用 `SliderDefaults.Thumb` 与 `SliderDefaults.Track`。`Slider` 发出 `valueChange(value)` 和 `valueChangeFinished()` 信号，QML 适配 Compose 的 `onValueChange` / `onValueChangeFinished` 回调。

五档 Expressive 轨道高度为 16 / 24 / 40 / 56 / 96 dp，外圆角为 8 / 8 / 12 / 16 / 28 dp，手柄高度为 44 / 44 / 52 / 68 / 108 dp。默认激活轨道 `primary`，非激活轨道 `secondaryContainer`；终点止点和刻度色由 `SliderColors` 提供。键盘焦点、拖动和按压均保留最小目标与状态层。

键盘支持方向键、Home/End、PageUp/PageDown；RTL 镜像水平操作。滑块以 `Accessible.Slider` 暴露当前值和增减操作。自定义轨道应保留焦点环、止点和禁用状态的可见对比度。
