# RangeSliderState 区间滑块状态

[RangeSlider](RangeSlider.md) · [Slider](Slider.md) · [截图](../screenshots/Slider/Variants.png)

`RangeSliderState` 是非可视状态对象，提供 `startValue`、`endValue`、`activeRangeStart`、`activeRangeEnd`、`steps`、`trackRange`、`coercedStartValueAsFraction` 和 `coercedEndValueAsFraction`。两个端点自动限制在范围内并保持顺序。

![RangeSlider](../screenshots/Slider/Variants.png)

`activeRangeStart` / `activeRangeEnd` 分别与 `startValue` / `endValue` 读写同一对端点，使用任一名称修改都会通知对应属性。状态对象自身没有输入或视觉内容。
