# TimeInput

[TimePicker 用法与交互](TimePicker.md) · [M3 规格](https://m3.material.io/components/time-pickers/specs) · [QML 源码](../../src/components/TimeInput/TimeInput.qml) · [示例场景](../../tools/screenshots/TimePicker/Variants.qml)

两个可编辑数字框共享 `TimePickerState`。输入时保留尚未补零的首位，错误值不覆盖有效时间。12 小时制显示 AM / PM，焦点可从小时推进到分钟。

![TimePicker · TimeInput 的使用场景](../screenshots/TimePicker/Variants.png)

**必填** · `TimePickerState`：`state`

**属性**

- `TimeInputColors`：`colors`
- `TimePickerShapes`：`shapes`
- `Component`：`toggle`

**内联类型** · `DigitBox`
