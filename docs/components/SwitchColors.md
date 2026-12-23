# SwitchColors 开关颜色

[组件总览](../components.md) · [概览](https://m3.material.io/components/switch/overview) · [指南](https://m3.material.io/components/switch/guidelines) · [规格](https://m3.material.io/components/switch/specs) · [无障碍](https://m3.material.io/components/switch/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/SwitchColors) · [源码](../../src/components/SwitchColors/SwitchColors.qml)

[Switch](Switch.md) 使用的 16 个 color 属性，对应 Compose Material 3 1.5.0 的 SwitchColors。可直接声明，也可用 [SwitchDefaults.colors()](SwitchDefaults.md) 创建。每个属性的完整名称由行前缀和列名组成，例如 `disabledUncheckedBorderColor`。

| 前缀 | ThumbColor | TrackColor | BorderColor | IconColor |
| --- | --- | --- | --- | --- |
| checked | onPrimary | primary | 透明 | primary |
| unchecked | outline | surfaceContainerHighest | outline | surfaceContainerHighest |
| disabledChecked | surface | onSurface 12% | 透明 | onSurface 38% |
| disabledUnchecked | onSurface 38% | surfaceContainerHighest 12% | onSurface 12% | surfaceContainerHighest 38% |

禁用颜色按所示比例合成到 surface 上，不对整个组件降低透明度。选中图标采用 M3 的 selected.icon.color 令牌 primary，而非规格配色示意及 Compose 默认的 onPrimaryContainer。悬停、聚焦和按下时的手柄色、状态层与焦点环由 [Appearance.switchControl](../../src/theme/Appearance.qml) 提供。

`copy(overrides = {})` 创建新的 SwitchColors，复制调用时的颜色值并按传入字段覆盖，不修改原对象。若需随主题重新计算，请使用声明式属性绑定或 [SwitchDefaults](SwitchDefaults.md) 的工厂。

```qml
import QtQuick
import MD3E.Components as M

QtObject {
    property M.SwitchColors defaults: M.SwitchColors {}
    property M.SwitchColors custom: defaults.copy({ uncheckedBorderColor: "#607D8B" })
}
```
