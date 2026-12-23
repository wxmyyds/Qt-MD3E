# RangeSliderState 区间滑块状态

[组件总览](../components.md) · [RangeSlider](RangeSlider.md) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/RangeSliderState) · [源码](../../src/components/RangeSliderState/RangeSliderState.qml)

管理 [RangeSlider](RangeSlider.md) 的起止数值、区间、步进刻度与拖动状态，始终保证 `startValue <= endValue`。

## 示例

```qml
import QtQuick
import MD3E.Components as M

M.RangeSliderState {
    startValue: 20
    endValue: 80
    steps: 9
    trackRange: Qt.point(0, 100)
}
```

## 接口

| 属性 | 默认值与用法 |
| --- | --- |
| `startValue`、`endValue` | `0`、`1`；选中区间起止值，自动夹取且不交叉 |
| `steps` | `0`；区间端点之间的离散步数（必须 `>= 0`） |
| `trackRange` | `Qt.point(0, 1)`，对应 Compose Material 3 1.5.0 的闭区间，x 为最小值，y 为最大值，要求 x ≤ y；总区间范围 |
| `tickFractions` | 只读数组；归一化刻度位置列表 |
| `coercedStartValueAsFraction`、`coercedEndValueAsFraction` | 只读 `real`；起止值在总区间中的归一化比例 `[0, 1]` |
| `isDragging` | 只读 `bool`；当前是否处于拖动状态 |
