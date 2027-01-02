# DateRangePicker

[DatePicker 用法与交互](DatePicker.md) · [M3 规格](https://m3.material.io/components/date-pickers/specs) · [C++ 声明](../../src/components/DateRangePicker/DateRangePicker.h) · [实现](../../src/components/DateRangePicker/DateRangePicker.cpp) · [月份视口](../../src/components/DatePicker/CalendarList.cpp) · [示例场景](../../tools/screenshots/DatePicker/Variants.qml)

通过必填 `state: DateRangePickerState` 管理开始日和结束日；先选起点，再选不早于起点的终点。两次选择之间可仅有起点。再次选择较早的日期会重设起点；同一天可作为两个端点。完整选择后再点击日期即开始下一次选择。确认范围前须检查两端均非 `null`。月份列表与 `state.displayedMonthMillis` 双向同步，日期单元格支持[键盘导航](DatePicker.md#尺寸状态与无障碍)。

默认摘要为单行，日期范围超过可用宽度时会省略末尾文字。实际宽度由宿主字体和区域格式决定；需要完整展示时可通过 `headline` 提供自定义摘要。

输入模式并排显示起止日期输入框，进入时按当前选择填值；结束日期无效时保留已选的起点。起点无效时清空两端，但不覆盖正在编辑的文本。以输入模式打开时，首次进入日历前不创建月份中的日期按钮。日历模式按首个可见月份同步状态，通过滚轮、拖动或键盘浏览，按实际周数布局各月。范围底色连接两个端点，RTL 下连接方向随日期列镜像。

![DatePicker · DateRangePicker 的使用场景](../screenshots/DatePicker/Variants.png)

**必填** · `DateRangePickerState`：`state`

**属性**

- `DatePickerFormatter`：`dateFormatter`
- `DatePickerColors`：`colors`
- `Component`：`title`、`headline`，默认显示 [DateRangePickerTitle、DateRangePickerHeadline](DateRangePickerDefaults.md)
- `bool`：`showModeToggle`（默认 `true`）
