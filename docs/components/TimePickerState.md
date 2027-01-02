# TimePickerState

[TimePicker 用法与交互](TimePicker.md) · [M3 规格](https://m3.material.io/components/time-pickers/specs) · [C++ 声明](../../src/components/TimePickerState/TimePickerState.h) · [实现](../../src/components/TimePickerState/TimePickerState.cpp) · [示例场景](../../tools/screenshots/TimePicker/Variants.qml)

`hour` 和 `minute` 是最后有效时间。输入属性可暂时无效；提交前检查 `isInputValid`。`is24hour` 默认为本地区域格式。运行时写入 `hour`（0–23）或 `minute`（0–59）会同步更新对应的输入值，即使写入的是上次有效值；超出范围的写入会被忽略。

![TimePicker · TimePickerState 的使用场景](../screenshots/TimePicker/Variants.png)

**属性**

- `int`：`initialHour`、`initialMinute`、`hour`、`minute`、`hourInput`、`minuteInput`、`selection`
- `bool`：`is24hour`

**只读** · `bool`：`isPm`、`isHourInputValid`、`isMinuteInputValid`、`isInputValid`
