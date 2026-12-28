# TextFieldColors 文本框配色

[组件总览](../components.md) · [概览](https://m3.material.io/components/text-fields/overview) · [指南](https://m3.material.io/components/text-fields/guidelines) · [规格](https://m3.material.io/components/text-fields/specs) · [无障碍](https://m3.material.io/components/text-fields/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [QML 源码](../../src/components/TextFieldColors/TextFieldColors.qml)

[TextField](TextField.md) 与 [OutlinedTextField](OutlinedTextField.md) 共用的非可视对象。填充式由 [TextFieldDefaults.colors()](TextFieldDefaults.md) 创建，描边式由 [OutlinedTextFieldDefaults.colors()](OutlinedTextFieldDefaults.md) 创建。`copy(overrides = {})` 复制当前值并覆盖指定属性，不修改原对象。

## 标准配色

40 个状态字段名为「状态前缀 + 角色 + Color」，例如 `focusedTextColor`、`errorSupportingTextColor`。优先级为 `disabled`、`error`、`focused`、`unfocused`。颜色过渡 150 ms。以下为默认主题角色：

| 角色 | 未聚焦 | 聚焦 | 错误 |
| --- | --- | --- | --- |
| Text | onSurface | onSurface | onSurface |
| Prefix、Suffix、LeadingIcon、Placeholder | onSurfaceVariant | onSurfaceVariant | onSurfaceVariant |
| Label | onSurfaceVariant | primary | error |
| TrailingIcon、SupportingText | onSurfaceVariant | onSurfaceVariant | error |
| Container | 填充式 surfaceContainerHighest、描边式透明 | 同左 | 同左 |
| Indicator | 填充式 onSurfaceVariant、描边式 outline | primary | error |

禁用时底色为 `onSurface` 的 4%（描边式透明），文字、图标与填充式底线为 `onSurface` 的 38%，描边式边框为 `onSurface` 的 12%。悬停的线条与状态层由文本框按主题处理，并非独立的颜色字段。

另有 `cursorColor`（primary）、`errorCursorColor`（error）和 `textSelectionColors`。选区对象含 `backgroundColor`（primaryContainer）和 `handleColor`（primary）。Qt 编辑器使用选区底色，选中文字取主题 onPrimaryContainer，不自绘选择手柄。

## 可选的色调配色

`TextFieldDefaults.tonalColors()` 使用 `surfaceContainer` 底色和透明指示线，禁用底色为 `onSurface` 的 10%。错误时用 `errorContainer`，标签和尾图标为 `onErrorContainer`。`OutlinedTextFieldDefaults.tonalColors()` 保持透明底色，普通和聚焦边框均用 `outlineVariant`。两种色调配色的聚焦标签均采用 `onSurfaceVariant`，形状通过 `shape` 单独设置。

![前两行为填充式及描边式色调配色](../screenshots/TextField/Options.png)

```qml
import QtQuick
import MD3E.Components as M

M.TextField {
    state: QtObject { property string text: "示例" }
    label: Text { text: "标题" }
    colors: M.TextFieldDefaults.tonalColors({ cursorColor: "teal" })
    shape: M.TextFieldDefaults.roundedShape
}
```
