# DatePickerDefaults

[DatePicker 用法与交互](DatePicker.md) · [M3 规格](https://m3.material.io/components/date-pickers/specs) · [QML 源码](../../src/components/DatePickerDefaults/DatePickerDefaults.qml) · [示例场景](../../tools/screenshots/DatePicker/Variants.qml)

提供年份范围、可选日期、日期格式器及默认标题与选中内容。`colors()` 允许按字段覆盖，`dateFormatter()` 处理区域化显示。

![DatePicker · DatePickerDefaults 的使用场景](../screenshots/DatePicker/Variants.png)

**只读**

- `real`：`tonalElevation`、`shape`
- `var`：`yearRange`
- `SelectableDates`：`allDates`

**工厂与方法** · `colors(overrides)`、`dateFormatter()`

**内联类型** · `DatePickerTitle`、`DatePickerHeadline`
