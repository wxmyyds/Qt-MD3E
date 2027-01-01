# SliderDefaults 滑块默认值

[Slider](Slider.md) · [RangeSlider](RangeSlider.md) · [VerticalSlider](VerticalSlider.md) · [截图](../screenshots/Slider/Variants.png)

`SliderDefaults` 是单例，公开尺寸枚举 `XSmall`、`Small`、`Medium`、`Large`、`XLarge`，`trackStopIndicatorSize`、`tickSize` 和 `colors(overrides)`。滑块插槽可直接使用独立类型 `SliderThumb`、`SliderTrack`、`SliderCenteredTrack` 和 `SliderValueIndicator`。

![滑块变体](../screenshots/Slider/Variants.png)

```qml
import QtQuick
import MD3E.Components as M

M.Slider {
    id: slider
    width: 320
    state: M.SliderState { value: 0.7 }
    sliderSize: M.SliderDefaults.Medium
    track: M.SliderCenteredTrack { sliderState: slider.state; sliderSize: slider.sliderSize }
    Accessible.name: "Balance"
}
```

QML 将 Compose 的默认对象方法和 slot lambda 映射为单例函数与 Component。自定义 `track` / `thumb` 时要保留 enabled、focused、pressed、visualFocus 和颜色状态。
