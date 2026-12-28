# SwitchColors 开关颜色

[Switch](Switch.md) · [SwitchDefaults](SwitchDefaults.md) · [截图](../screenshots/Switch/States.png)

`SwitchColors` 提供四组状态、每组四个角色：`checkedThumbColor`、`checkedTrackColor`、`checkedBorderColor`、`checkedIconColor`，对应的 `unchecked*`、`disabledChecked*` 和 `disabledUnchecked*`。

![Switch 颜色](../screenshots/Switch/States.png)

默认角色遵循 Compose Material 3：选中轨道 `primary`、手柄 `onPrimary`、图标 `onPrimaryContainer`；未选中轨道 `surfaceContainerHighest`、手柄和描边 `outline`。禁用颜色按主题合成，不把整个控件统一设置为半透明。`copy(overrides)` 返回新的颜色对象。
