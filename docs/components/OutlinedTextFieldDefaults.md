# OutlinedTextFieldDefaults 描边式文本框默认值

非可视单例，为 [OutlinedTextField](OutlinedTextField.md) 提供 Expressive 默认值。主题配置位于 [Appearance.textField](../../src/theme/Appearance.qml)。状态、排版、动效、键盘和无障碍由宿主文本框处理。

![填充与描边的色调配色、上方标签的多行输入和始终缩小的缺口标签](../screenshots/TextField/Options.png)

| 属性或函数 | 默认值与用途 |
| --- | --- |
| minWidth / minHeight | 推荐宽度 280 dp，容器最小高 56 dp。布局可调整宽度。 |
| shape / roundedShape | 默认圆角 4 dp；可选圆角 12 dp。 |
| unfocusedBorderThickness / focusedBorderThickness | 分别为 1、2 dp。 |
| colors(overrides = {}) | 默认配色：透明底，普通描边 `outline`、聚焦描边 `primary`。 |
| tonalColors(overrides = {}) | 创建 [TextFieldColors](TextFieldColors.md)，透明底、outlineVariant 描边，可按属性名覆盖。 |
| contentPaddingWithLabel(start, top, end, bottom) | 有框内标签时默认 16、8、16、8 dp。 |
| contentPaddingWithoutLabel(start, top, end, bottom) | 缺口标签、无标签或上方标签时默认均为 16 dp。 |

内距函数返回包含 start、top、end、bottom 的对象。start 和 end 按布局方向解释。缺口标签的垂直内距固定采用主题 `inputPadding`。配色工厂接受 `focusedBorderColor`、`unfocusedBorderColor`、`disabledBorderColor` 和 `errorBorderColor`，返回对象中的相应字段名为 `…IndicatorColor`。

## 示例

```qml
import QtQuick
import MD3E.Components as M

M.OutlinedTextField {
    state: QtObject { property string text: "" }
    label: Text { text: "名称" }
    labelPosition: M.TextFieldLabelPosition.inside()
    shape: M.OutlinedTextFieldDefaults.roundedShape
    contentPadding: M.OutlinedTextFieldDefaults.contentPaddingWithLabel(20, 8, 20, 8)
    colors: M.OutlinedTextFieldDefaults.tonalColors()
}
```

## 官方依据

[概述](https://m3.material.io/components/text-fields/overview) · [指南](https://m3.material.io/components/text-fields/guidelines) · [规格与令牌](https://m3.material.io/components/text-fields/specs) · [无障碍](https://m3.material.io/components/text-fields/accessibility) · [Compose Material 3 API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar)
