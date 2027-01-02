# Checkbox 复选框

[组件总览](../components.md) · [源码](../../src/components/Checkbox/Checkbox.cpp) · [CheckboxDefaults](CheckboxDefaults.md) · [CheckboxColors](CheckboxColors.md) · [截图](../screenshots/Checkbox/States.png)

官方依据：[Checkbox Overview](https://m3.material.io/components/checkbox/overview) · [Guidelines](https://m3.material.io/components/checkbox/guidelines) · [Specs](https://m3.material.io/components/checkbox/specs) · [Accessibility](https://m3.material.io/components/checkbox/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

`Checkbox` 是不带标签的选择指示器。标签、整行点击和多项联动由父布局组合；这与 Compose `Checkbox` 的纯原子组件语义一致。

![Checkbox 的 On、Off 与 Indeterminate 状态](../screenshots/Checkbox/States.png)

```qml
import QtQuick
import MD3E.Components as M

M.Checkbox {
    checked: true
    onCheckedChange: value => checked = value
    Accessible.name: "接收通知"
}
```

`checked` 和 `onCheckedChange` 是必填受控接口。回调接收建议的新值，组件不代替宿主写回；传 `onCheckedChange: null` 可作为只绘制指示器的非交互内容。`colors` 可传 [CheckboxColors](CheckboxColors.md)，`interactionSource` 可观察状态。

## 视觉与状态

容器 18 × 18 dp、圆角 2 dp、未选中描边 2 dp，交互状态层直径 40 dp；可交互实例的最小目标为 48 × 48 dp。选中底色为 `primary`、勾线为 `onPrimary`；未选中透明底、`onSurfaceVariant` 描边；禁用颜色由 `CheckboxColors` 提供。按压使用涟漪而不叠加状态层，键盘焦点环使用 `secondary`。

勾号与横线由 `QQuickPaintedItem` 使用 `QPainterPath` 绘制，以快速效果动效过渡；`checkmarkStrokeWidth` 和 `outlineStrokeWidth` 默认均取 `CheckboxDefaults.strokeWidth`。这是 Qt Quick 对 Compose 路径绘制的适配。错误颜色不作为组件内置 bool，需通过 `CheckboxDefaults.colors({ ... })` 传入颜色。

## 无障碍

交互实例以 `Accessible.CheckBox` 暴露 `checked`；三态由 [TriStateCheckbox](TriStateCheckbox.md) 设置 `Accessible.checkStateMixed`。请在相邻标签或父行上提供有意义的名称，不要把颜色作为唯一的错误或选择提示。真实读屏播报尚未在本地离屏环境验证。
