# OutlinedTextField 描边式文本框

用于需要增强边界对比的表单。完整属性、插槽、键盘与无障碍行为见 [TextField](TextField.md)。必填 state，默认多行。采用 [OutlinedTextFieldDefaults](OutlinedTextFieldDefaults.md) 的外观和 [TextFieldColors](TextFieldColors.md) 的四态配色。

透明容器使用 1 dp 的 outlineVariant 描边，无底线或投影。错误时描边、标签、尾图标、光标与辅助文字为 error，输入仍为 onSurface。未聚焦时悬停显示 8% 状态层；聚焦时保持透明背景，使用 1 dp 光标。禁用内容为 onSurface 38%。键盘焦点环独立于边框，primary 3 dp、内缩 3 dp；鼠标或触摸编辑不显示键盘环。

隐式宽 280 dp，容器最小高 56 dp，圆角 12 dp。图标 24 dp，左右内距 16 dp。输入为 bodyLarge，缩小标签和辅助文字为 labelSmall。标签移动 350 ms，颜色过渡 150 ms，占位文字淡入 300 ms、淡出 150 ms。

按 Expressive 规范默认采用 [inside()](TextFieldLabelPosition.md)，不使用 Compose 1.5.0 默认的 Cutout，也不在描边上开口。描边色按令牌 outlineVariant，而非配色图的 outline。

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

## 官方依据

[概述](https://m3.material.io/components/text-fields/overview) · [指南](https://m3.material.io/components/text-fields/guidelines) · [规格与令牌](https://m3.material.io/components/text-fields/specs) · [无障碍](https://m3.material.io/components/text-fields/accessibility) · [Compose Material 3 API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar)
