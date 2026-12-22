# ScrollFieldState 滚轮状态

[组件总览](../components.md) · [ScrollField 规范和交互](ScrollField.md) · [源码](../../src/components/ScrollFieldState/ScrollFieldState.qml)

非可视状态对象，对应 [AndroidX Compose Material 3](https://developer.android.com/reference/kotlin/androidx/compose/material3/ScrollFieldState) 1.5.0 的 `ScrollFieldState`。用 QML 对象声明代替 `rememberScrollFieldState(itemCount, index)`，在字段外创建可独立读取和控制选择。

```qml
import QtQuick
import MD3E.Components as M

Column {
    spacing: 16
    M.ScrollFieldState { id: seconds; itemCount: 60; index: 15 }
    M.ScrollField { state: seconds; contentDescription: "秒数，0 到 59" }
    M.Button { text: "设为 30 秒"; onClicked: seconds.animateScrollToOption(30) }
}
```

| 接口 | 类型与行为 |
| --- | --- |
| `itemCount` | 必填正整数，表示不重复的选项数。只有一个选项时仅显示中心项。非正数无有效选项，不应作为正常配置。 |
| `index` | 初始索引，默认 0，仅初始化时读取。 |
| `selectedOption` | 可读写整数。滚动中为当前最接近中心的索引，写入新值立即定位。 |
| `targetOption` | 只读整数。吸附或动画的目标，静止时等于 `selectedOption`。 |
| `isScrollInProgress` | 只读布尔值，拖动或动画期间为真。 |
| `scrollToOption(option)` | 取消进行中的动画并立即定位。 |
| `animateScrollToOption(option)` | 从当前位置动画到目标。调用不阻塞，观察状态属性获知进度。 |

索引从 0 开始。手势和方向键循环，初始化及程序定位则将索引限制在 `0…itemCount - 1`。需要显示即时预览时绑定 `selectedOption`，需要等待静止时同时检查 `isScrollInProgress`。外观、主题、键盘和无障碍由 [ScrollField](ScrollField.md) 提供，状态对象自身没有界面或焦点。
