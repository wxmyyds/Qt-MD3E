# RangeSlider 区间滑块

[Slider](Slider.md) · [RangeSliderState](RangeSliderState.md) · [SliderColors](SliderColors.md) · [C++ 声明](../../src/components/RangeSlider/RangeSlider.h) · [共享实现](../../src/components/Slider/SliderControl.cpp) · [截图](../screenshots/Slider/Variants.png)

`RangeSlider` 使用两个手柄在同一水平轨道选择闭区间。必填 `state`，支持 `sliderSize`、`colors`、`showValueIndicator`、`valueFormatter`、`startThumb`、`endThumb` 和 `track`。

![RangeSlider](../screenshots/Slider/Variants.png)

```qml
import QtQuick
import MD3E.Components as M

M.RangeSlider {
    width: 320
    state: M.RangeSliderState { startValue: 20; endValue: 80; trackRange: Qt.point(0, 100) }
    onValueChange: (start, end) => console.log(start, end)
}
```

`RangeSliderState` 通过 `startValue` / `endValue`（及 Compose 风格别名 `activeRangeStart` / `activeRangeEnd`）约束两个端点不交叉。组件发出 `valueChange(startValue, endValue)` 与 `valueChangeFinished()`；宿主负责响应业务状态。两个手柄分别参与 Tab 和无障碍 Slider 语义，距离相等时根据拖动方向选择端点。区间滑块不显示轨内图标。
