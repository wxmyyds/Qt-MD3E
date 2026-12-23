# SwitchDefaults 开关默认值

[组件总览](../components.md) · [概览](https://m3.material.io/components/switch/overview) · [指南](https://m3.material.io/components/switch/guidelines) · [规格](https://m3.material.io/components/switch/specs) · [无障碍](https://m3.material.io/components/switch/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/SwitchDefaults) · [源码](../../src/components/SwitchDefaults/SwitchDefaults.qml)

[Switch](Switch.md) 的默认值单例，对应 Compose Material 3 1.5.0 的 SwitchDefaults。

- `iconSize`：只读 real，默认 16 dp。对应 Compose 的 IconSize，按 QML 属性命名规则使用小写首字母。
- `colors(overrides = {})`：创建独立的 [SwitchColors](SwitchColors.md)。QML 以键值对象表达 Compose 的可选命名参数。未指定的颜色保持主题绑定。

```qml
import QtQuick
import MD3E.Theme
import MD3E.Components as M

M.Switch {
    id: syncSwitch
    property bool syncEnabled: false
    checked: syncEnabled
    onCheckedChange: value => syncSwitch.syncEnabled = value
    Accessible.name: "自动同步"
    colors: M.SwitchDefaults.colors({
        checkedTrackColor: Theme.colors.tertiary,
        checkedThumbColor: Theme.colors.onTertiary
    })
}
```

尺寸、状态反馈与动效由 [Appearance.switchControl](../../src/theme/Appearance.qml) 提供。此单例不创建可视控件，也不处理输入。
