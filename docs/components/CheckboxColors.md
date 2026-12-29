# CheckboxColors 复选框颜色

[Checkbox](Checkbox.md) · [CheckboxDefaults](CheckboxDefaults.md) · [截图](../screenshots/Checkbox/States.png)

`CheckboxColors` 提供选中、未选中、禁用和半选颜色：`checkedCheckmarkColor`、`uncheckedCheckmarkColor`、`checkedBoxColor`、`uncheckedBoxColor`、三组禁用底色，以及 `checkedBorderColor`、`uncheckedBorderColor` 和三组禁用描边。`copy(overrides)` 返回独立对象。

![Checkbox 颜色](../screenshots/Checkbox/States.png)

默认遵循 `primary/onPrimary`、`onSurfaceVariant` 与 38% `onSurface`。状态层和涟漪颜色由组件根据当前状态使用，不重复写入颜色对象。
