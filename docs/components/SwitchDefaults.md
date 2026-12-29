# SwitchDefaults 开关默认值

[Switch](Switch.md) · [SwitchColors](SwitchColors.md) · [截图](../screenshots/Switch/States.png)

`SwitchDefaults` 是 QML 单例，对应 Compose `SwitchDefaults`。`iconSize` 默认 16 dp；`colors(overrides)` 返回新的 [SwitchColors](SwitchColors.md)。

![Switch 状态](../screenshots/Switch/States.png)

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Theme

M.Switch {
    checked: true
    onCheckedChange: value => checked = value
    colors: M.SwitchDefaults.colors({ checkedTrackColor: Theme.colors.tertiary })
}
```

Qt 属性名使用 `iconSize` 而不是 Compose 常量的首字母大写形式；其余颜色字段通过对象字面量覆盖。
