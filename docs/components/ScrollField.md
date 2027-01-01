# ScrollField 滚轮字段

[组件总览](../components.md) · [ScrollFieldState](ScrollFieldState.md) · [ScrollFieldDefaults](ScrollFieldDefaults.md) · [ScrollFieldColors](ScrollFieldColors.md) · [C++ 声明](../../src/components/ScrollField/ScrollField.h) · [实现](../../src/components/ScrollField/ScrollField.cpp) · [截图](../screenshots/ScrollField/Default.png)

官方依据：[Scroll fields Overview](https://m3.material.io/components/scroll-fields/overview) · [Guidelines](https://m3.material.io/components/scroll-fields/guidelines) · [Specs](https://m3.material.io/components/scroll-fields/specs) · [Accessibility](https://m3.material.io/components/scroll-fields/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

`ScrollField` 从循环选项中滚动选择一项。它是独立字段，不包含时间语义；[TimeScroll](TimePicker.md) 等组件可组合它表示时间。

![默认 ScrollField](../screenshots/ScrollField/Default.png)

```qml
import QtQuick
import MD3E.Components as M

M.ScrollField {
    state: M.ScrollFieldState { itemCount: 60; index: 7 }
    contentDescription: "Seconds, 0 to 59"
}
```

## 接口

`state` 必填 [ScrollFieldState](ScrollFieldState.md)，`contentDescription` 必填。`fieldAccessibilityDescription` 默认读出本地化索引；`colors` 默认为 [ScrollFieldColors](ScrollFieldColors.md)；`field` 是可选 Component，根项接收 `index`、`selected` 和 `enabled`。`interactionSource` 可观察 hovered/focused/pressed。

默认容器高 120 dp、圆角 16 dp；滚轮字段项高 52 dp。选中项使用 `onSurface` 和强调排版，未选中项使用 `outline`；容器默认为 `surfaceContainerLowest`。禁用使用颜色对象中的禁用字段。上下拖动、滚轮、上下键和无障碍增减动作循环索引，Tab 只聚焦整个字段。

Qt 适配：Compose 的 field lambda 改为 Component；`state` 在这里专指滚轮状态对象，组件不是 `Item.state` 的状态机。若用户需要直接输入，应在外部组合 TextField 或 TimeInput，而不是让 ScrollField 同时承担两条编辑链路。
