# DatePickerState

[DatePicker 用法与交互](DatePicker.md) · [M3 规格](https://m3.material.io/components/date-pickers/specs) · [C++ 声明](../../src/components/DatePickerState/DatePickerState.h) · [实现](../../src/components/DatePickerState/DatePickerState.cpp) · [共享状态](../../src/components/DatePickerState/DateStateBase.cpp) · [示例场景](../../tools/screenshots/DatePicker/Variants.qml)

保存单日选择和当前展示月份，时间戳使用 UTC 毫秒。编辑和日历共享 `selectedDateMillis`，清空选择使用 `null`。输入不完整、无效或不可选时，`selectedDateMillis` 为 `null`。切换模式时，有选择则显示选中日所在月，否则保留浏览月份。

![DatePicker · DatePickerState 的使用场景](../screenshots/DatePicker/Variants.png)

**属性**

- `var`：`initialSelectedDateMillis`、`initialDisplayedMonthMillis`、`selectedDateMillis`、`yearRange`、`locale`
- `int`：`initialDisplayMode`、`displayMode`
- `real`：`displayedMonthMillis`
- `SelectableDates`：`selectableDates`
