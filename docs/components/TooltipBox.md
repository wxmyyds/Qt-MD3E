# TooltipBox

[Tooltip 用法与交互](Tooltip.md) · [M3 规格](https://m3.material.io/components/tooltips/specs) · [QML 源码](../../src/components/TooltipBox/TooltipBox.qml) · [示例场景](../../tools/screenshots/Tooltip/Variants.qml)

默认插槽 `content` 提供锚点。非持久提示可由悬停或键盘视觉焦点触发；持久提示由调用方通过 `state.show()` 和 `state.dismiss()` 控制。带操作的内容应能取得焦点。

锚点随 `TooltipBox` 创建。弹窗首次打开时，Qt 会在定位前同步创建 `tooltip` 插槽的内容。若 `TooltipBox` 自身隐藏或禁用，仅调用 `state.show()` 不会创建提示内容。不要依赖提示内容的 `Component.onCompleted` 来初始化锚点。

[Compose Material 3 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) 中，`Tooltip.kt` 将提示交给 `BasicTooltipBox`，后者根据 [TooltipState](https://developer.android.com/reference/kotlin/androidx/compose/material3/TooltipState) 的可见状态组合弹窗。Qt 版关闭后保留已创建的内容，重开时沿用其局部状态和绑定，直到替换 `tooltip` 或销毁 `TooltipBox`。

![Tooltip · TooltipBox 的使用场景](../screenshots/Tooltip/Variants.png)

**必填** · `Component`：`tooltip`

**默认插槽** · `content`

**属性**

- `int`：`positioning`
- `real`：`spacingBetweenTooltipAndAnchor`
- `TooltipState`：`state`
- `bool`：`focusable`、`enableUserInput`、`hasAction`
