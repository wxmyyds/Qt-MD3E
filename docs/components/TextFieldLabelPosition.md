# TextFieldLabelPosition 文本框标签位置

[TextField](TextField.md) 与 [OutlinedTextField](OutlinedTextField.md) 的非可视位置工厂。QML 使用小写函数表示 Compose 的 Inside、Cutout 和 Above 构造器。

![填充与描边的色调配色、上方标签的多行输入和始终缩小的缺口标签](../screenshots/TextField/Options.png)

- inside(isAlwaysMinimized = false, minimizedAlignment = Qt.AlignLeft, expandedAlignment = Qt.AlignLeft)：填充式默认框内浮动。首参数为 true 时始终缩小。空框展开标签用 bodyLarge，缩小后为 bodySmall，位置、字号与字重在 350 ms 内过渡。
- cutout(isAlwaysMinimized = false, minimizedAlignment = Qt.AlignLeft, expandedAlignment = Qt.AlignLeft)：描边式默认值，缩小时标签跨顶边，缺口在文字两侧各多留 4 dp。上方预留 8 dp。
- above(alignment = Qt.AlignLeft)：固定在容器上方，使用缩小标签，水平内距 4 dp，距容器 4 dp。高度与间隔计入隐式高度。

Qt.AlignLeft、Qt.AlignHCenter、Qt.AlignRight 分别对应逻辑起始、居中和末端，RTL 时自动镜像。标签插槽通过 parent.labelMinimizedProgress 读取 0 到 1 的缩小进度。标签应简短，并作为编辑器的无障碍名称。状态和键盘操作由文本框处理。

## 示例

```qml
import QtQuick
import MD3E.Components as M

M.OutlinedTextField {
    state: QtObject { property string text: "" }
    labelPosition: M.TextFieldLabelPosition.above()
    label: Text { text: "收件地址" }
}
```

[C++ 声明](../../src/components/TextFieldLabelPosition/TextFieldLabelPosition.h) · [实现](../../src/components/TextFieldLabelPosition/TextFieldLabelPosition.cpp)

## 官方依据

[概述](https://m3.material.io/components/text-fields/overview) · [指南](https://m3.material.io/components/text-fields/guidelines) · [规格与令牌](https://m3.material.io/components/text-fields/specs) · [无障碍](https://m3.material.io/components/text-fields/accessibility) · [Compose Material 3 API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar)
