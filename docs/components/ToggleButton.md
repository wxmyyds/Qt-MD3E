# ToggleButton 切换按钮

[组件总览](../components.md) · [概览](https://m3.material.io/components/buttons/overview) · [指南](https://m3.material.io/components/buttons/guidelines) · [规格与令牌](https://m3.material.io/components/buttons/specs) · [无障碍](https://m3.material.io/components/buttons/accessibility) · [Compose Material 3 1.5.0](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [AndroidX 源码](https://github.com/androidx/androidx/blob/81a15b38f0c7/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/ToggleButton.kt)

用持续的选中态表示开关或筛选条件。每次激活只请求更改；宿主决定是否接受，也负责互斥和多选规则。

![四种切换按钮，上排未选中，下排已选中](../screenshots/Button/Toggle.png)

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.FilledTonalToggleButton {
    id: pin
    property bool pinned: false
    checked: pinned
    onCheckedChange: next => pinned = next
    buttonSize: M.ToggleButtonSize.medium
    icon: MaterialSymbol { text: "push_pin"; fill: pin.checked ? 1 : 0 }
    Text { text: qsTr("Pin") }
}
```

| 类型 | 未选中：容器 / 内容 | 已选中：容器 / 内容 |
| --- | --- | --- |
| `ToggleButton` | surfaceContainer / onSurfaceVariant | primary / onPrimary |
| `ElevatedToggleButton` | surfaceContainerLow / primary | primary / onPrimary |
| `FilledTonalToggleButton` | secondaryContainer / onSecondaryContainer | secondary / onSecondary |
| `OutlinedToggleButton` | 透明 / onSurfaceVariant | inverseSurface / inverseOnSurface，无边框 |

## 接口与状态

必填 `checked: bool` 和 `onCheckedChange: var`；回调接收下一布尔值。`enabled` 默认开启。`icon: Component` 可省略，`content` 是默认标签插槽。`buttonSize` 使用 [ToggleButtonSize](ToggleButtonSize.md) 的 `extraSmall`、`small`（默认）、`medium`、`large`、`extraLarge`。高度、间距、图标和排版见 [Button 尺寸表](Button.md)。

`shapes: ToggleButtonShapes` 的 `shape`、`pressedShape`、`checkedShape` 表示静止、按下、选中形状；按下优先，使用 FastSpatial。默认从全圆角切换为方圆角，`squareShapesFor(buttonSize)` 反转两种静止形状。`colors: ToggleButtonColors` 在普通四个颜色字段外增加 `checkedContainerColor` 和 `checkedContentColor`。`elevation: ToggleButtonElevation`、`border` 和 `contentPadding` 可覆盖；描边款默认不投影，选中取消描边，抬升款默认 1 dp、悬停 3 dp。

[C++ 声明](../../src/components/ToggleButton/ToggleButton.h) · [实现](../../src/components/ToggleButton/ToggleButtonBase.cpp)

对应的默认值工厂为 [ToggleButtonDefaults](ToggleButtonDefaults.md)、[ElevatedToggleButtonDefaults](ElevatedToggleButtonDefaults.md)、[FilledTonalToggleButtonDefaults](FilledTonalToggleButtonDefaults.md)、[OutlinedToggleButtonDefaults](OutlinedToggleButtonDefaults.md)。各款均提供 `colors()`、`shapesFor()`、`squareShapesFor()` 和 `contentPaddingFor()`。

Tab 进入至少 48 dp 的热区；点击、Space 或 Enter 请求切换。键盘焦点环、状态层、涟漪和可选 `interactionSource` 同普通按钮。禁用不触发请求。控件以可勾选角色暴露当前值，名称使用标签或 `Accessible.name`，不要靠颜色传达选择状态。
