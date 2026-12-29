# DatePickerDialog

[DatePicker 用法与交互](DatePicker.md) · [M3 规格](https://m3.material.io/components/date-pickers/specs) · [QML 源码](../../src/components/DatePickerDialog/DatePickerDialog.qml) · [示例场景](../../tools/screenshots/DatePicker/DatePickerDialog.qml)

在模态层中容纳日期或日期范围选择器。`shape` 默认取 `DatePickerDefaults.shape`（28dp），同时控制日历与输入模式的顶部圆角。窗口高度不足时正文可滚动，确认和取消按钮保持可见。确认按钮应在单日或范围两端均已有效选择时启用，读取状态后明确关闭；取消或系统退出时可直接丢弃草稿。

![DatePicker · DatePickerDialog 的使用场景](../screenshots/DatePicker/DatePickerDialog.png)

**必填** · `Component`：`confirmButton`

**默认插槽** · `content`

**属性**

- `bool`：`visibleInOverlay`
- `var`：`onDismissRequest`
- `Component`：`dismissButton`
- `real`：`shape`、`tonalElevation`
- `DatePickerColors`：`colors`
- `QtObject`：`properties`

**只读** · `bool`：`opened`

绑定 `visibleInOverlay` 时，按钮和 `onDismissRequest` 回调只更新宿主状态。详见[显示绑定与关闭策略](Dialog.md#显示绑定与关闭策略)。

**方法** · `open()`、`close()`
