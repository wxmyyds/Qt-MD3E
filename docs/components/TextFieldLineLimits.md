# TextFieldLineLimits 文本框行数限制

非可视单例，配置 [TextField](TextField.md) 或 [OutlinedTextField](OutlinedTextField.md) 的 lineLimits，不限制总字符数。状态、动效、焦点和辅助说明由文本框提供。

![填充与描边的色调配色、上方标签的多行输入和始终缩小的缺口标签](../screenshots/TextField/Options.png)

- Default：默认多行，最少 1 行，不指定可见行数上限。
- SingleLine：单行，横向滚动，回车触发 keyboardAction()。
- multiLine(minHeightInLines = 1, maxHeightInLines = 2147483647)：多行，回车换行，达到上限后在框内纵向滚动。两个参数必须为正整数，最小值不得超过最大值，最大值不得超过 2147483647，否则抛出 RangeError。

Qt 6.8 的纯文本编辑器不能直接设置固定行距。首行至少预留主题正文行高，后续行使用原生排版高度。行数受限时按当前内容的平均行距计算视口，混合字体下每行高度可能不同。切换单行与多行时，原生编辑器重新排版并保留 state.text、插入位置和编辑焦点来源，不保留编辑器本地撤销历史或选区。编辑时缩小可见行数会自动滚动到光标位置。

## 示例

```qml
import QtQuick
import MD3E.Components as M

M.TextField {
    state: QtObject { property string text: "" }
    lineLimits: M.TextFieldLineLimits.multiLine(2, 5)
    label: Text { text: "说明" }
}
```

[C++ 声明](../../src/components/TextFieldLineLimits/TextFieldLineLimits.h) · [实现](../../src/components/TextFieldLineLimits/TextFieldLineLimits.cpp)

## 官方依据

[概述](https://m3.material.io/components/text-fields/overview) · [指南](https://m3.material.io/components/text-fields/guidelines) · [规格与令牌](https://m3.material.io/components/text-fields/specs) · [无障碍](https://m3.material.io/components/text-fields/accessibility) · [Compose Material 3 API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar)
