# TextField 填充式文本框

用于表单中的普通文本输入。默认用 `surfaceContainerHighest` 填充，顶部两角 4 dp，底端直角带指示线，没有投影或点击涟漪。底色与背景对比不足时，可改用 [OutlinedTextField](OutlinedTextField.md)。同一表单宜统一样式。导入时使用模块别名，避免与 Qt Quick Controls 的同名组件混淆。

![填充式输入：空值、聚焦、前后缀、错误、禁用](../screenshots/TextField/Filled.png)

## 公开接口

| 属性或信号 | 类型、默认值 | 用法 |
| --- | --- | --- |
| state | QtObject，必填 | 对象须提供可写的 string text。输入写回 state.text，宿主也可直接替换或清空。选区、光标和撤销历史由编辑器管理。 |
| enabled / readOnly | bool，true / false | 禁用后跳过导航；只读时可以聚焦、选中和复制。 |
| textStyle | font，bodyLarge | 输入、占位符和前后缀的字体。 |
| labelPosition | [TextFieldLabelPosition](TextFieldLabelPosition.md).inside() | 框内浮动、始终缩小或在容器上方显示。 |
| label / placeholder | Component，null | 简短的单行标签与空值提示。为最长翻译预留宽度。 |
| leadingIcon / trailingIcon | Component，null | 头尾图标或 [IconButton](IconButton.md)。清除按钮由宿主按需提供。 |
| prefix / suffix | Component，null | 货币符号、单位等固定内容，不写入 state.text。 |
| supportingText | Component，null | 辅助说明、计数或错误信息。Text 允许换行。 |
| isError | bool，false | 宿主负责校验和替换辅助说明；不自动限制字符数。 |
| lineLimits | [TextFieldLineLimits](TextFieldLineLimits.md).Default | 默认多行，单行须显式选择 SingleLine。 |
| keyboardOptions | int，Qt.ImhNone | Qt 输入法提示，例如 Qt.ImhDigitsOnly；不能替代校验。 |
| keyboardAction() | 信号 | 单行回车提交时触发，在 onKeyboardAction 中读取 state.text。 |
| shape / contentPadding | var，默认顶部两角 4 dp / 内距对象 | 圆角半径或分角对象和逻辑内距，见 [TextFieldDefaults](TextFieldDefaults.md)。 |
| colors | [TextFieldColors](TextFieldColors.md) | 默认由 `TextFieldDefaults.colors()` 创建；色调样式可选 `tonalColors()`。 |
| interactionSource | QtObject，null | 传入时提供可写 bool hovered、pressed、focused。 |

## 布局与动效

正文默认继承应用的字体族。库不自动选择、内置或注册正文字体；如需指定字体族，可在导入 `MD3E.Theme` 后显式设置 [`Fonts.ui`](../../src/theme/Fonts.h)。

隐式宽度 280 dp，容器至少高 56 dp。水平内距和图标到内容的间距均为 16 dp；图标 24 dp，距容器边缘 12 dp，操作目标 48 dp。有框内标签时上下内距各 8 dp，否则各 16 dp。辅助文字与容器间隔 4 dp，水平内距 16 dp，计入隐式高度。正文和展开标签用 bodyLarge（16/24），缩小标签和辅助文字用 bodySmall（12/16）。首行至少预留 24 dp；多行按 Qt 实际排版高度伸展，额外的垂直留白只在整段上下保留一次。RTL 时起止侧、图标和编辑器对齐随方向切换。

框内标签在空框失焦时垂直居中；聚焦、有内容、输入法预编辑或设置始终缩小时上浮。仅设置 `isError` 不会让空框标签上浮。标签位置、字号和字重随 FastSpatial（350 ms）过渡，静止时按实际字号排版。颜色和前后缀淡变用 FastEffects（150 ms）。占位提示随标签上浮淡入（300 ms）、回落淡出（150 ms），开始输入即隐藏。输入行在标签移开后显现，避免光标穿过标签。按 Expressive 状态图，未聚焦时悬停显示 8% 状态层；默认底线为 1 dp 的 `onSurfaceVariant`，悬停为 `onSurface`。编辑聚焦由 `primary` 标签、2 dp 底线和 2 dp 光标提示，不叠加 10% 整框聚焦底色。颜色与禁用透明度见 [TextFieldColors](TextFieldColors.md)。

填充式容器使用悬停状态层和底部指示线，不创建描边路径。M3 Expressive 设计稿已移除底线；这里遵循 Compose Material 3 1.5.0 的 `TextFieldDefaults.Container`，保留 `indicatorLine`。

## 输入与无障碍

Tab / Shift+Tab 依次访问头部操作、编辑器和尾部操作。编辑器无独立焦点环，交互图标按各自组件显示焦点。单行回车提交，多行回车换行。使用原生输入法、文本选择和撤销。

标签作为编辑器无障碍名称，辅助文字作为描述。没有文字标签时请设置 Accessible.name；自定义说明可设置 Accessible.description。错误时通过 trailingIcon 提供错误图标，替代清除操作。用具体纠错建议替换常规说明，错误说明使用 AlertMessage 及主动播报。图标按钮需说明操作，计数器需说明当前值和上限。

## Qt 适配与限制

采用 Compose Material 3 1.5.0 的 state 重载，不并存 value 重载。内容参数用 Component，键盘操作用信号。标准文字插槽的根项为 `Text` 时，组件会应用相应的排版与颜色；自定义根项可读取 `parent.contentColor`。默认样式采用 Compose 1.5.0 的 `colors()` 与 `shape`，不把可选的色调配色和 12 dp 圆角作为默认值。连排分组由表单布局管理。不包含密码框、输入输出转换、布局回调、外控滚动或底层装饰器。

## 其他配置

![填充与描边的色调配色、上方标签的多行输入和始终缩小的缺口标签](../screenshots/TextField/Options.png)

## 示例

```qml
import QtQuick
import MD3E.Components as M

M.TextField {
    id: nameField
    state: QtObject { property string text: "" }
    lineLimits: M.TextFieldLineLimits.SingleLine
    label: Text { text: "姓名" }
    placeholder: Text { text: "请输入姓名" }
    supportingText: Text { text: nameField.isError ? "姓名不能为空" : "请填写姓名" }
    onKeyboardAction: isError = !state.text.trim()
}
```

## 原生实现

[TextField](../../src/components/TextField/TextField.cpp) 与描边款共用 [FieldControl](../../src/components/TextField/FieldControl.h)、[布局](../../src/components/TextField/FieldLayout.cpp) 和 [编辑器](../../src/components/TextField/FieldEditor.cpp)。编辑器使用 `QTextDocument`、`QTextCursor` 与 Qt 输入法事件处理纯文本，使用 `QQuickPaintedItem` 绘制。

## 官方依据

[概述](https://m3.material.io/components/text-fields/overview) · [指南](https://m3.material.io/components/text-fields/guidelines) · [规格与令牌](https://m3.material.io/components/text-fields/specs) · [无障碍](https://m3.material.io/components/text-fields/accessibility) · [Compose Material 3 API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar)
