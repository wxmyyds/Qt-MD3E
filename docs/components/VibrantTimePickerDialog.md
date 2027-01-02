# VibrantTimePickerDialog

[TimePicker 用法与交互](TimePicker.md) · [M3 规格](https://m3.material.io/components/time-pickers/specs) · [C++ 声明](../../src/components/VibrantTimePickerDialog/VibrantTimePickerDialog.h) · [共享实现](../../src/components/TimePickerDialog/TimePickerDialog.cpp) · [示例场景](../../tools/screenshots/TimePicker/VibrantTimePickerDialog.qml)

鲜明时间对话框，使用 `TimePickerDialogDefaults.vibrantContainerColor`。内容区直接呈现选择器，不显示标准标题行。模式切换和确认操作位于下方。

![TimePicker · VibrantTimePickerDialog 的使用场景](../screenshots/TimePicker/VibrantTimePickerDialog.png)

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
