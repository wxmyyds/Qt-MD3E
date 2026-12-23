# SliderState 单值滑块状态

[组件总览](../components.md) · [Slider](Slider.md) · [VerticalSlider](VerticalSlider.md) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/SliderState) · [源码](../../src/components/SliderState/SliderState.qml)

管理 [Slider](Slider.md) 与 [VerticalSlider](VerticalSlider.md) 的当前值、取值区间、步进数和拖动状态。

## 示例

```qml
import QtQuick
import MD3E.Components as M

M.SliderState {
    value: 40
    steps: 4
    trackRange: Qt.point(0, 100)
}
```

## 接口

| 属性 | 默认值与用法 |
| --- | --- |
| `value` | `0`；当前值，默认自动夹取至 `[trackRange.x, trackRange.y]` 并吸附到最近步进点 |
| `steps` | `0`；区间端点之间的离散档位数（`steps = 4` 表示共 6 个可选值，必须 `>= 0`）；`0` 为连续模式 |
| `trackRange` | `Qt.point(0, 1)`，对应 Compose Material 3 1.5.0 的闭区间，x 为最小值，y 为最大值，要求 x ≤ y；取值区间端点 |
| `shouldAutoSnap` | `true`；设为 `false` 时允许程序写入非步进中间值（用于自定义过渡动画） |
| `tickFractions` | 只读数组；离散模式下返回归一化刻度位置列表，连续模式为空数组 |
| `coercedValueAsFraction` | 只读 `real`；当前值在区间中的归一化比例 `[0, 1]` |
| `isDragging` | 只读 `bool`；当前是否处于指针拖动状态 |
