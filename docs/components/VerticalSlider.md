# VerticalSlider 垂直滑块

[Slider](Slider.md) · [SliderState](SliderState.md) · [源码](../../src/components/VerticalSlider/VerticalSlider.qml) · [截图](../screenshots/Slider/Variants.png)

`VerticalSlider` 与 Slider 共享状态、颜色、尺寸和轨道插槽，仅将主轴旋转为垂直方向。`topToBottom` 默认 true，表示从上到下递增；设为 false 时底部为最小值。

![VerticalSlider](../screenshots/Slider/Variants.png)

```qml
import QtQuick
import MD3E.Components as M

M.VerticalSlider {
    width: 96; height: 220
    state: M.SliderState { value: 0.6 }
    topToBottom: false
    sliderSize: M.SliderDefaults.Small
    Accessible.name: "Volume"
}
```

Up/Down、PageUp/PageDown、Home/End 按 `topToBottom` 方向调整。Qt 适配使用旋转布局和 `vertical` 内部属性，不改变 `SliderState` 的值域。
