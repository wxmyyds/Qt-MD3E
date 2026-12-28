# DateRangePickerState

[DatePicker 用法与交互](DatePicker.md) · [M3 规格](https://m3.material.io/components/date-pickers/specs) · [QML 源码](../../src/components/DateRangePickerState/DateRangePickerState.qml) · [示例场景](../../tools/screenshots/DatePicker/Variants.qml)

使用 UTC 毫秒指定范围。`setSelection(startDateMillis, endDateMillis)` 一次提交两个端点；结束日不得早于开始日。

![DatePicker · DateRangePickerState 的使用场景](../screenshots/DatePicker/Variants.png)

**属性**

- `var`：`initialSelectedStartDateMillis`、`initialSelectedEndDateMillis`、`initialDisplayedMonthMillis`、`selectedStartDateMillis`、`selectedEndDateMillis`、`yearRange`、`locale`
- `int`：`initialDisplayMode`、`displayMode`
- `real`：`displayedMonthMillis`
- `SelectableDates`：`selectableDates`

**方法** · `setSelection(startDateMillis, endDateMillis)`
