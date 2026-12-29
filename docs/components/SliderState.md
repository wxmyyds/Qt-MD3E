# SliderState 滑块状态

[Slider](Slider.md) · [VerticalSlider](VerticalSlider.md) · [SliderDefaults](SliderDefaults.md) · [截图](../screenshots/Slider/Variants.png)

`SliderState` 是非可视对象，公开 `value`、`steps`、`trackRange`、`shouldAutoSnap`、`coercedValueAsFraction` 和内部拖动元数据。`value` 与 `trackRange` 为 real，`trackRange` 用 `Qt.point(minimum, maximum)` 表达。

![Slider 状态驱动的变体](../screenshots/Slider/Variants.png)

当 `steps > 0` 且 `shouldAutoSnap` 为 true 时，值会吸附到离散档位。组件在用户操作后更新状态并发出 `valueChange`；程序也可以直接绑定或设置 `state.value`。状态对象不创建界面、不处理焦点。
