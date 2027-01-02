# DatePickerColors

[DatePicker 用法与交互](DatePicker.md) · [M3 规格](https://m3.material.io/components/date-pickers/specs) · [C++ 源码](../../src/components/DatePickerColors/DatePickerColors.cpp) · [示例场景](../../tools/screenshots/DatePicker/Variants.qml)

为标题、日期、年份、今天和区间背景分别指定颜色。选中与禁用组合有独立角色；输入模式使用 `dateTextFieldColors`。

![DatePicker · DatePickerColors 的使用场景](../screenshots/DatePicker/Variants.png)

**属性**

- `color`：`containerColor`、`titleContentColor`、`headlineContentColor`、`weekdayContentColor`、`subheadContentColor`、`navigationContentColor`、`yearContentColor`、`disabledYearContentColor`、`currentYearContentColor`、`selectedYearContentColor`、`disabledSelectedYearContentColor`、`selectedYearContainerColor`、`disabledSelectedYearContainerColor`、`dayContentColor`、`disabledDayContentColor`、`selectedDayContentColor`、`disabledSelectedDayContentColor`、`selectedDayContainerColor`、`disabledSelectedDayContainerColor`、`todayContentColor`、`todayDateBorderColor`、`dayInSelectionRangeContentColor`、`dayInSelectionRangeContainerColor`、`dividerColor`
- `TextFieldColors`：`dateTextFieldColors`

**方法** · `copy(overrides = {})` 默认深复制 `dateTextFieldColors`，修改原调色板不会影响副本。若调用 `copy({ dateTextFieldColors: custom })`，副本直接引用传入的 `custom` 对象。
