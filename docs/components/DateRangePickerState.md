# DateRangePickerState

[DatePicker 用法与交互](DatePicker.md) · [M3 规格](https://m3.material.io/components/date-pickers/specs) · [C++ 声明](../../src/components/DateRangePickerState/DateRangePickerState.h) · [实现](../../src/components/DateRangePickerState/DateRangePickerState.cpp) · [共享状态](../../src/components/DatePickerState/DateStateBase.cpp) · [示例场景](../../tools/screenshots/DatePicker/Variants.qml)

使用 UTC 毫秒指定范围。`setSelection(startDateMillis, endDateMillis)` 一次提交两个端点；结束日不得早于开始日。输入时起点无效会清空两端，终点无效则保留有效起点。`displayedMonthMillis` 与范围列表的首个可见月份同步；切换模式时，已有起点则显示起点所在月。

![DatePicker · DateRangePickerState 的使用场景](../screenshots/DatePicker/Variants.png)

**属性**

- `var`：`initialSelectedStartDateMillis`、`initialSelectedEndDateMillis`、`initialDisplayedMonthMillis`、`selectedStartDateMillis`、`selectedEndDateMillis`、`yearRange`、`locale`
- `int`：`initialDisplayMode`、`displayMode`
- `real`：`displayedMonthMillis`
- `SelectableDates`：`selectableDates`

**方法** · `setSelection(startDateMillis, endDateMillis)`
