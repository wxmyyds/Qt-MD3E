# ToggleableState 可切换状态

[Checkbox](Checkbox.md) · [TriStateCheckbox](TriStateCheckbox.md) · [截图](../screenshots/Checkbox/States.png)

`ToggleableState` 是公开枚举，包含 `On`、`Off`、`Indeterminate`。它是 QML 对 Compose `ToggleableState` 的适配，不是 Singleton 属性对象。

![三态状态](../screenshots/Checkbox/States.png)

```qml
import QtQuick
import MD3E.Components as M

M.TriStateCheckbox {
    property int selectedCount: 2
    state: selectedCount === 3 ? M.ToggleableState.On
        : selectedCount > 0 ? M.ToggleableState.Indeterminate : M.ToggleableState.Off
    onClick: () => selectedCount = selectedCount === 3 ? 0 : 3
    Accessible.name: "全部项目"
}
```
