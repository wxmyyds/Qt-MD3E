# CheckboxDefaults 复选框默认值

[Checkbox](Checkbox.md) · [CheckboxColors](CheckboxColors.md) · [截图](../screenshots/Checkbox/States.png)

`CheckboxDefaults` 是单例，提供 `strokeWidth: 2` 和 `colors(overrides)` 工厂。工厂返回新的 [CheckboxColors](CheckboxColors.md)，不修改全局主题。

![Checkbox 状态](../screenshots/Checkbox/States.png)

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Theme

M.Checkbox {
    checked: false
    onCheckedChange: value => checked = value
    colors: M.CheckboxDefaults.colors({ checkedBoxColor: Theme.colors.tertiary })
}
```
