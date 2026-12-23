# SliderDefaults 滑块默认件与尺寸枚举

[组件总览](../components.md) · [Slider](Slider.md) · [VerticalSlider](VerticalSlider.md) · [RangeSlider](RangeSlider.md) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/SliderDefaults) · [源码](../../src/components/SliderDefaults/SliderDefaults.qml)

提供滑块尺寸枚举、默认颜色配置、手柄、标准轨道、居中轨道和数值气泡组件模板。

## 示例

```qml
import QtQuick
import MD3E.Components as M

Item {
    width: 300; height: 80
    M.SliderState { id: st; value: 0; valueRangeStart: -50; valueRangeEnd: 50 }
    M.Slider {
        anchors.centerIn: parent
        width: 260
        state: st
        sliderSize: M.SliderDefaults.Medium
        track: M.SliderDefaults.CenteredTrack {
            sliderState: st
            sliderSize: M.SliderDefaults.Medium
        }
    }
}
```

## 成员

| 成员 | 说明 |
| --- | --- |
| `Size` | 枚举：`XSmall`（默认）、`Small`、`Medium`、`Large`、`XLarge` |
| `Colors` | 滑块配色对象，包含 `thumbColor`、`activeTrackColor`、`inactiveTrackColor`、`activeTickColor`、`inactiveTickColor` 及对应禁用色 |
| `Thumb` | 默认竖条手柄（垂直滑块为横条），支持按压/聚焦收窄和 `secondary` 焦点环 |
| `Track` | 默认轨道，支持连续止点、离散刻度、自定义圆角与 `insetIcon`（M/L/XL 标准滑块） |
| `CenteredTrack` | 从轨道中点向两侧展开激活段的居中轨道 |
| `ValueIndicator` | 悬浮数值气泡胶囊（最小 48×44 dp，`inverseSurface` / `inverseOnSurface`） |
