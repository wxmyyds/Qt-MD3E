# OutlinedTextFieldDefaults 描边式文本框默认值

非可视 C++ 单例，为 [OutlinedTextField](OutlinedTextField.md) 提供默认尺寸、形状、内距和配色。主题配置位于 [Appearance.textField](../../src/theme/Appearance.cpp)。状态、排版、动效、键盘和无障碍由宿主文本框处理。

![填充与描边的色调配色、上方标签的多行输入和始终缩小的缺口标签](../screenshots/TextField/Options.png)

| 属性或函数 | 默认值与用途 |
| --- | --- |
| minWidth / minHeight | 推荐宽度 280 dp，容器最小高 56 dp。布局可调整宽度。 |
| shape / roundedShape | 默认圆角 4 dp；可选圆角 12 dp。 |
| unfocusedBorderThickness / focusedBorderThickness | 分别为 1、2 dp。 |
| colors(overrides = {}) | 默认配色：透明底，普通描边 `outline`、聚焦描边 `primary`。 |
| tonalColors(overrides = {}) | 透明底，普通和聚焦描边均为 `outlineVariant`，聚焦标签为 `onSurfaceVariant`。 |
| contentPaddingWithLabel(start, top, end, bottom) | 有框内标签时默认 16、8、16、8 dp。 |
| contentPaddingWithoutLabel(start, top, end, bottom) | 缺口标签、无标签或上方标签时默认均为 16 dp。 |

两个配色工厂每次都返回独立的 [TextFieldColors](TextFieldColors.md)。`overrides` 只覆盖指定字段，其余字段随主题更新。四种描边参数 `focusedBorderColor`、`unfocusedBorderColor`、`disabledBorderColor` 和 `errorBorderColor` 对应返回对象中的 `…IndicatorColor`。同一状态同时指定两种写法时，以 `…IndicatorColor` 为准。

内距与 [TextFieldDefaults](TextFieldDefaults.md) 共用实现，返回包含 `start, top, end, bottom` 的对象。起止侧按布局方向解释，省略参数或传 `undefined` 时使用对应主题值，显式 `0` 不会被替换。缺口标签的垂直内距固定采用主题 `inputPadding`。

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

## 实现与依据

[C++ 声明](../../src/components/OutlinedTextFieldDefaults/OutlinedTextFieldDefaults.h) · [工厂实现](../../src/components/OutlinedTextFieldDefaults/OutlinedTextFieldDefaults.cpp) · [宿主状态解析](../../src/components/TextField/FieldControl.cpp)

与 Compose Material 3 1.5.0 的 `tonalOutlinedTextFieldColors` 不同，本库的色调配色保持容器透明，禁用描边采用 `disabledColor` 和 `disabledOpacity`，错误描边采用 `errorColor`。

[概述](https://m3.material.io/components/text-fields/overview) · [指南](https://m3.material.io/components/text-fields/guidelines) · [规格与令牌](https://m3.material.io/components/text-fields/specs) · [无障碍](https://m3.material.io/components/text-fields/accessibility) · [Compose Material 3 API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar)
