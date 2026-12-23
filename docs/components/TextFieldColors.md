# TextFieldColors 文本框配色

[TextField](TextField.md) 与 [OutlinedTextField](OutlinedTextField.md) 共用的非可视对象。直接构造使用填充式默认值；描边式使用 [OutlinedTextFieldDefaults](OutlinedTextFieldDefaults.md).tonalColors()。copy(overrides = {}) 复制当前值并覆盖指定属性，不修改原对象。

属性名为状态前缀 + 角色 + Color，例如 focusedTextColor、errorSupportingTextColor。优先级依次为 disabled、error、focused、unfocused。颜色过渡 150 ms；布局、键盘和无障碍由宿主处理。

| 角色 | 常规和聚焦 | 错误 |
| --- | --- | --- |
| Text、Prefix、Suffix | onSurface | onSurface |
| LeadingIcon、Placeholder | onSurfaceVariant | onSurfaceVariant |
| Label、TrailingIcon | onSurfaceVariant | 填充式 onErrorContainer，描边式 error |
| SupportingText | onSurfaceVariant | error |
| Container | 填充式 surfaceContainer，描边式透明 | 填充式 errorContainer，描边式透明 |
| Indicator | 填充式透明，描边式 outlineVariant | 填充式透明，描边式 error |

填充式错误容器内的标签和尾图标采用 onErrorContainer，而不是令牌中的 error，以满足标签 4.5:1、图标 3:1 的对比度要求。框外的错误说明仍用 error。使用框外标签时可通过 errorLabelColor 单独指定 error。自定义配色需对实际背景重新核验对比度。

禁用时填充底色为 onSurface 10%，文字、图标及描边为 onSurface 38%。cursorColor 为 primary，errorCursorColor 为 error。textSelectionColors 包含 backgroundColor 和 handleColor，默认 primaryContainer 和 primary；Qt 编辑器使用选区底色，选中文字取主题 onPrimaryContainer，不自绘选择手柄。常规悬停状态层用 onSurface，错误悬停状态层用 onError。

## 示例

```qml
import QtQuick
import MD3E.Components as M

M.TextField {
    state: QtObject { property string text: "示例" }
    label: Text { text: "标题" }
    colors: M.TextFieldDefaults.tonalColors({cursorColor: "teal"})
}
```

## 官方依据

[概述](https://m3.material.io/components/text-fields/overview) · [指南](https://m3.material.io/components/text-fields/guidelines) · [规格与令牌](https://m3.material.io/components/text-fields/specs) · [无障碍](https://m3.material.io/components/text-fields/accessibility) · [Compose Material 3 API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar)
