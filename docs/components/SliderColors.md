# SliderColors 滑块颜色

[Slider](Slider.md) · [SliderDefaults](SliderDefaults.md) · [截图](../screenshots/Slider/Variants.png)

`SliderColors` 提供十个颜色字段：`thumbColor`、`activeTrackColor`、`activeTickColor`、`inactiveTrackColor`、`inactiveTickColor` 及对应的 `disabledThumbColor`、`disabledActiveTrackColor`、`disabledActiveTickColor`、`disabledInactiveTrackColor`、`disabledInactiveTickColor`。`copy(overrides)` 返回新的颜色对象。

![滑块颜色与终点止点](../screenshots/Slider/Variants.png)

`resolvedThumbColor(enabled)`、`resolvedTrackColor(enabled, active)` 和 `resolvedTickColor(enabled, active)` 根据状态解析当前角色。启用态默认激活轨道为 `primary`、非激活轨道为 `secondaryContainer`；禁用色由主题合成。
