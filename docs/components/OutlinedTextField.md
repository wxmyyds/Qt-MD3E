# OutlinedTextField 描边式文本框

用于需要增强边界对比的表单。完整属性、插槽、键盘与无障碍行为见 [TextField](TextField.md)。必填 state，默认多行。采用 [OutlinedTextFieldDefaults](OutlinedTextFieldDefaults.md) 的外观和 [TextFieldColors](TextFieldColors.md) 的四态配色。

![描边式输入：空值、聚焦、前后缀、错误、禁用](../screenshots/TextField/Outlined.png)

透明容器使用 1 dp 的 `outline` 描边，无底线或投影。未聚焦时悬停将描边改为 `onSurface`，不叠加填充状态层。聚焦时描边为 2 dp 的 `primary`，不另画焦点环。光标宽 2 dp。错误时描边、标签、尾图标、光标与辅助文字为 `error`，输入仍为 `onSurface`；错误时悬停描边取 `onErrorContainer`。禁用内容为 `onSurface` 38%，描边为 `onSurface` 12%。

隐式宽 280 dp，容器最小高 56 dp，四角 4 dp。图标 24 dp，左右内距 16 dp。输入为 bodyLarge，缩小标签和辅助文字为 bodySmall（12/16）。标签移动 350 ms，颜色过渡 150 ms，占位文字淡入 300 ms、淡出 150 ms。

默认采用 [cutout()](TextFieldLabelPosition.md)，容器上方预留 8 dp。聚焦或输入后，标签移至顶边，左右各留 4 dp 的描边缺口。也可选 `inside()`、`above()` 或始终缩小的 `cutout(true)`。第二行展示 `inside()` 配合色调描边，最后一行为始终缩小的缺口标签。

![填充与描边的色调配色、上方标签的多行输入和始终缩小的缺口标签](../screenshots/TextField/Options.png)

描边式容器由 [原生绘制层](../../src/components/TextField/FieldDecoration.cpp) 在同一条路径上绘制边框和标签缺口，不创建填充式的悬停状态层或底部指示线。M3 Expressive 设计稿将标签移到框内；这里遵循 Compose Material 3 1.5.0 的 `OutlinedTextField` 默认值 `TextFieldLabelPosition.Cutout()`，保留顶边缺口。

## 示例

```qml
import QtQuick
import MD3E.Components as M

M.OutlinedTextField {
    state: QtObject { property string text: "" }
    label: Text { text: "备注" }
    lineLimits: M.TextFieldLineLimits.multiLine(2, 4)
    supportingText: Text { text: "可选填" }
}
```

[C++ 声明](../../src/components/OutlinedTextField/OutlinedTextField.h) · [实现](../../src/components/OutlinedTextField/OutlinedTextField.cpp) · [共享编辑与交互](../../src/components/TextField/FieldControl.cpp)

## 官方依据

[概述](https://m3.material.io/components/text-fields/overview) · [指南](https://m3.material.io/components/text-fields/guidelines) · [规格与令牌](https://m3.material.io/components/text-fields/specs) · [无障碍](https://m3.material.io/components/text-fields/accessibility) · [Compose Material 3 API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar)
