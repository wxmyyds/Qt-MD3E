# RadioButton 单选按钮

[组件总览](../components.md) · [RadioButtonDefaults](RadioButtonDefaults.md) · [RadioButtonColors](RadioButtonColors.md) · [源码](../../src/components/RadioButton/RadioButton.qml) · [截图](../screenshots/RadioButton/States.png)

官方依据：[Radio Button Overview](https://m3.material.io/components/radio-button/overview) · [Guidelines](https://m3.material.io/components/radio-button/guidelines) · [Specs](https://m3.material.io/components/radio-button/specs) · [Accessibility](https://m3.material.io/components/radio-button/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

`RadioButton` 是不带标签的受控单选指示器。多个选项的互斥值由宿主维护，标签通常放在同一行并触发同一个 `onClick`。

![RadioButton 选择组](../screenshots/RadioButton/States.png)

```qml
import QtQuick
import MD3E.Components as M

Column {
    id: options
    property int choice: 1
    Repeater {
        model: ["全部", "收藏"]
        delegate: M.RadioButton {
            required property int index
            required property string modelData
            selected: options.choice === index
            onClick: () => options.choice = index
            Accessible.name: modelData
        }
    }
}
```

`selected` 与 `onClick` 必填。`onClick: null` 时只绘制指示器；`colors` 使用 [RadioButtonColors](RadioButtonColors.md)，默认工厂见 [RadioButtonDefaults](RadioButtonDefaults.md)。Qt 适配用 `Component`、布局和 `Accessible` 表达 Compose 的 modifier、组合内容和语义。

默认图标外径 20 dp、描边 2 dp、内点视觉直径 10 dp（官方 12 dp token 减半描边后的实际绘制结果），非交互自然占位为 24 dp，交互目标至少 48 dp。状态层直径 40 dp，颜色和内点使用主题动效。标签由宿主提供并负责整行的触控目标与无障碍名称。
