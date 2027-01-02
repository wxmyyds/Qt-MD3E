# DateRangePickerDefaults

[DatePicker 用法与交互](DatePicker.md) · [M3 规格](https://m3.material.io/components/date-pickers/specs) · [C++ 声明](../../src/components/DateRangePickerDefaults/DateRangePickerDefaults.h) · [实现](../../src/components/DateRangePickerDefaults/DateRangePickerDefaults.cpp) · [示例场景](../../tools/screenshots/DatePicker/Variants.qml)

范围选择器使用 `DateRangePickerDefaults` 的默认文案。`DateRangePickerTitle` 和 `DateRangePickerHeadline` 在 `MD3E.Components` 中直接使用，可传给面板的 `title`、`headline` 插槽。配色和格式器通过 [DatePickerDefaults](DatePickerDefaults.md) 创建。

![DatePicker · DateRangePickerDefaults 的使用场景](../screenshots/DatePicker/Variants.png)

**标题和摘要** · 两者都支持 `displayMode`，默认 `DisplayMode.Picker`。标题使用 `labelLarge`，摘要使用 `titleLarge`，默认 `onSurfaceVariant`，可用 `color` 覆盖。

`DateRangePickerHeadline` 另接收 `selectedStartDateMillis`、`selectedEndDateMillis`、`dateFormatter`、`locale`。端点为可空的 UTC 毫秒值，未选择的一端显示相应提示。摘要以短横线分隔两端，单行显示，行尾省略；无障碍名称使用长日期。
