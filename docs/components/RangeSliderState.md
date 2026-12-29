# RangeSliderState 区间滑块状态

[RangeSlider](RangeSlider.md) · [Slider](Slider.md) · [截图](../screenshots/Slider/Variants.png)

`RangeSliderState` 是非可视状态对象，提供 `startValue`、`endValue`、`activeRangeStart`、`activeRangeEnd`、`steps`、`trackRange`、`coercedStartValueAsFraction` 和 `coercedEndValueAsFraction`。两个端点自动限制在范围内并保持顺序。

![RangeSlider](../screenshots/Slider/Variants.png)

`activeRangeStart` / `activeRangeEnd` 是与 Compose 命名一致的 QML alias；`startValue` / `endValue` 是项目原生可写属性。状态对象自身没有输入或视觉内容。
