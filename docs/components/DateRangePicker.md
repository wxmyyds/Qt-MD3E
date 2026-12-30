# DateRangePicker

[DatePicker 用法与交互](DatePicker.md) · [M3 规格](https://m3.material.io/components/date-pickers/specs) · [QML 源码](../../src/components/DateRangePicker/DateRangePicker.qml) · [示例场景](../../tools/screenshots/DatePicker/Variants.qml)

通过必填 `state: DateRangePickerState` 管理开始日和结束日；先选起点，再选不早于起点的终点。两次选择之间可仅有起点。确认范围前须检查两端均非 `null`。月份列表与 `state.displayedMonthMillis` 双向同步，日期单元格支持[键盘导航](DatePicker.md#尺寸状态与无障碍)。

输入模式并排显示起止日期输入框，进入时按当前选择填值；结束日期无效时保留已选的起点。以输入模式打开时，首次进入日历前不创建月份中的日期按钮。

![DatePicker · DateRangePicker 的使用场景](../screenshots/DatePicker/Variants.png)

**必填** · `DateRangePickerState`：`state`

**属性**

- `DatePickerFormatter`：`dateFormatter`
- `DatePickerColors`：`colors`
- `Component`：`title`、`headline`
- `bool`：`showModeToggle`
