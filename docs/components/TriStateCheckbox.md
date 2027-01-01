# TriStateCheckbox 三态复选框

[Checkbox](Checkbox.md) · [ToggleableState](ToggleableState.md) · [源码](../../src/components/TriStateCheckbox/TriStateCheckbox.cpp) · [截图](../screenshots/Checkbox/States.png)

`TriStateCheckbox` 对应 Compose 的三态 API，用 `state` 表示 `ToggleableState.On`、`Off` 或 `Indeterminate`，用 `onClick` 通知宿主循环或计算状态。

![三态 Checkbox](../screenshots/Checkbox/States.png)

```qml
import QtQuick
import MD3E.Components as M

M.TriStateCheckbox {
    state: M.ToggleableState.Indeterminate
    onClick: () => state = state === M.ToggleableState.On ? M.ToggleableState.Off : M.ToggleableState.On
    Accessible.name: "全部项目"
}
```

`state` 和 `onClick` 必填。组件不自行更改 `state`；勾线与横线由组件绘制。颜色、尺寸、状态层和焦点行为继承 [Checkbox](Checkbox.md)。
