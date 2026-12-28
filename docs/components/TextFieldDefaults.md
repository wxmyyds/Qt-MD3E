# TextFieldDefaults 填充式文本框默认值

非可视单例，为 [TextField](TextField.md) 提供 Expressive 默认值。主题配置位于 [Appearance.textField](../../src/theme/Appearance.qml)。状态、排版、动效、键盘和无障碍由宿主文本框处理。

![填充与描边的色调配色、上方标签的多行输入和始终缩小的缺口标签](../screenshots/TextField/Options.png)

| 属性或函数 | 默认值与用途 |
| --- | --- |
| minWidth / minHeight | 推荐宽度 280 dp，容器最小高 56 dp。布局可调整宽度。 |
| shape / roundedShape | 默认顶部两角 4 dp、底部直角；可选统一圆角 12 dp。 |
| unfocusedIndicatorThickness / focusedIndicatorThickness | 底线厚度 1 / 2 dp。 |
| colors(overrides = {}) | 默认工厂，`surfaceContainerHighest` 填充，未聚焦底线为 `onSurfaceVariant`，聚焦底线为 `primary`。 |
| tonalColors(overrides = {}) | 创建 [TextFieldColors](TextFieldColors.md)，surfaceContainer 填充、无底线，可按属性名覆盖。 |
| contentPaddingWithLabel(start, top, end, bottom) | 有框内标签时默认 16、8、16、8 dp。 |
| contentPaddingWithoutLabel(start, top, end, bottom) | 无标签或上方标签时默认均为 16 dp。 |

内距函数返回包含 start、top、end、bottom 的对象。start 和 end 按布局方向解释。`tonalColors()` 和 `roundedShape` 可独立指定；更换配色不会自动更换形状。

## 示例

```qml
import QtQuick
import MD3E.Components as M

M.TextField {
    state: QtObject { property string text: "" }
    label: Text { text: "名称" }
    shape: M.TextFieldDefaults.roundedShape
    contentPadding: M.TextFieldDefaults.contentPaddingWithLabel(20, 8, 20, 8)
    colors: M.TextFieldDefaults.tonalColors()
}
```

## 官方依据

[概述](https://m3.material.io/components/text-fields/overview) · [指南](https://m3.material.io/components/text-fields/guidelines) · [规格与令牌](https://m3.material.io/components/text-fields/specs) · [无障碍](https://m3.material.io/components/text-fields/accessibility) · [Compose Material 3 API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar)
