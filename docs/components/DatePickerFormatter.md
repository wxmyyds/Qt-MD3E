# DatePickerFormatter

[DatePicker 用法与交互](DatePicker.md) · [M3 规格](https://m3.material.io/components/date-pickers/specs) · [C++ 声明](../../src/components/DatePickerFormatter/DatePickerFormatter.h) · [实现](../../src/components/DatePickerFormatter/DatePickerFormatter.cpp) · [示例场景](../../tools/screenshots/DatePicker/Variants.qml)

从 UTC 时间戳取得日历日期，再按传入的 `locale` 格式化，避免本地时区导致日期偏移。`forContentDescription` 可选择较长的播报格式。

![DatePicker · DatePickerFormatter 的使用场景](../screenshots/DatePicker/Variants.png)

**方法** · `formatMonthYear(monthMillis, locale)`、`formatDate(dateMillis, locale, forContentDescription)`
