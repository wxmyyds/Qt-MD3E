# TimePickerDialog

[TimePicker 用法与交互](TimePicker.md) · [M3 规格](https://m3.material.io/components/time-pickers/specs) · [QML 源码](../../src/components/TimePickerDialog/TimePickerDialog.qml) · [示例场景](../../tools/screenshots/TimePicker/TimePickerDialog.qml)

标准时间选择对话框。提供必填确认按钮，并通过默认内容插槽放入表盘、双输入框或滚轮。内容变化时弹窗按可见项重新测量。

![TimePicker · TimePickerDialog 的使用场景](../screenshots/TimePicker/TimePickerDialog.png)

**必填** · `Component`：`confirmButton`

**默认插槽** · `content`

**属性**

- `bool`：`visibleInOverlay`
- `var`：`onDismissRequest`
- `Component`：`dismissButton`、`title`、`modeToggleButton`
- `real`：`shape`
- `color`：`containerColor`
- `QtObject`：`properties`

**只读** · `bool`：`opened`

绑定 `visibleInOverlay` 时，按钮和 `onDismissRequest` 回调只更新宿主状态。详见[显示绑定与关闭策略](Dialog.md#显示绑定与关闭策略)。

**方法** · `open()`、`close()`
