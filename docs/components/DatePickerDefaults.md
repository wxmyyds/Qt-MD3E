# DatePickerDefaults

[DatePicker 用法与交互](DatePicker.md) · [M3 规格](https://m3.material.io/components/date-pickers/specs) · [C++ 声明](../../src/components/DatePickerDefaults/DatePickerDefaults.h) · [实现](../../src/components/DatePickerDefaults/DatePickerDefaults.cpp) · [示例场景](../../tools/screenshots/DatePicker/Variants.qml)

`DatePickerDefaults` 是单例。默认年份范围为 1900–2100（含两端），`allDates` 不限制日期，`tonalElevation` 为 0，`shape` 跟随 `Appearance.datePicker.modalRadius`。`colors()` 和 `dateFormatter()` 每次返回独立对象，`colors(overrides)` 支持按字段覆盖，其余配色随主题更新。

![DatePicker · DatePickerDefaults 的使用场景](../screenshots/DatePicker/Variants.png)

**只读**

- `real`：`tonalElevation`、`shape`
- `var`：`yearRange`
- `SelectableDates`：`allDates`

**工厂与方法** · `colors(overrides)`、`dateFormatter()`

**标题和摘要** · 在 `MD3E.Components` 中直接使用 `DatePickerTitle`、`DatePickerHeadline`。二者的 `displayMode` 默认 `DisplayMode.Picker`。标题使用 `labelLarge`；摘要使用 `headlineLarge`，支持可空的 `selectedDateMillis`、`dateFormatter` 和 `locale`，未选中时按模式显示提示，超出可用宽度时在行尾省略。默认文字色为 `onSurfaceVariant`，可用 `color` 覆盖。

```qml
import QtQuick
import MD3E.Components as M

M.DatePicker {
    id: picker
    state: M.DatePickerState {}
    title: M.DatePickerTitle { displayMode: picker.state.displayMode }
    headline: M.DatePickerHeadline {
        selectedDateMillis: picker.state.selectedDateMillis
        displayMode: picker.state.displayMode
        dateFormatter: picker.dateFormatter
        locale: picker.state.locale
    }
}
```
