# SelectableDates

[DatePicker 用法与交互](DatePicker.md) · [M3 规格](https://m3.material.io/components/date-pickers/specs) · [C++ 声明](../../src/components/SelectableDates/SelectableDates.h) · [实现](../../src/components/SelectableDates/SelectableDates.cpp) · [示例场景](../../tools/screenshots/DatePicker/Variants.qml)

日期和年份分别经 `isSelectableDate`、`isSelectableYear` 判断。用 `isSelectableDateFn` 和 `isSelectableYearFn` 注入谓词；日期参数是 UTC 毫秒，年份参数是整数。

![DatePicker · SelectableDates 的使用场景](../screenshots/DatePicker/Variants.png)

**属性** · `var`：`isSelectableDateFn`、`isSelectableYearFn`

**方法** · `isSelectableDate(utcTimeMillis)`、`isSelectableYear(year)`
