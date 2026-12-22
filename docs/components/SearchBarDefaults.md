# SearchBarDefaults.InputField 搜索输入框

[组件总览](../components.md) · [Search 用法与交互](SearchBar.md) · [官方规格](https://m3.material.io/components/search/specs) · [无障碍](https://m3.material.io/components/search/accessibility) · [源码](../../src/components/SearchBarDefaults/SearchBarDefaults.qml)

`M.SearchBarDefaults.InputField` 是 Compose Material 3 1.5.0 状态式输入框的 QML 内联类型，使用 Qt 单行文本编辑。放入搜索入口和展开布局的 `inputField` 插槽。`SearchBarDefaults` 是类型容器，本身不渲染。另提供 `M.SearchBarDefaults.EnterAlwaysSearchBarScrollBehavior`，用于[搜索应用栏](AppBarWithSearch.md)的反向滚动即显，配置见 [SearchBarScrollState](SearchBarScrollState.md)。

| 参数 | 类型与行为 |
| --- | --- |
| `textFieldState` | 必填 `QtObject`，带可写字符串 `text`。宿主写入该属性可替换或清空查询，用户编辑会同步写回。 |
| `searchBarState` | 必填 [SearchBarState](SearchBarState.md)。 |
| `onSearch` | 收到 `search(string query)` 信号，处理提交；文本变化可观察 `textFieldState.text`。 |
| `enabled`、`readOnly` | 原生布尔属性，默认分别为 true、false。只读仍可展开查看结果。 |
| `placeholder`、`prefix`、`suffix` | 可选 `Component`。提示用 Text 时自动应用输入字体、提示色和末尾省略，名称取提示文字。使用其他内容时请显式提供 `Accessible.name`。 |
| `leadingIcon`、`trailingIcon` | 可选 `Component`，放置搜索图标、返回、清空等。交互项单独处理点击和键盘激活。 |
| `shape` | 状态层及焦点环的圆角基准，默认 28。 |
| `colors` | 可覆盖 `focusedTextColor`、`unfocusedTextColor`、`disabledTextColor`、`cursorColor` 以及 `focusedPlaceholderColor`、`unfocusedPlaceholderColor`、`disabledPlaceholderColor`。 |
| `interactionSource` | 默认 null；可传入具有可写 `hovered`、`focused`、`pressed` 布尔属性的对象，观察可见输入框的当前状态。 |

输入和提示采用 bodyLarge（16/24），输入和前图标 `onSurface`，提示和后图标 `onSurfaceVariant`，光标 `primary`。图标 24，头像 30，操作目标至少 48，目标与文字间隔 4，无图标侧留 16。图标插槽由宿主设色和标注。禁用内容按 38% `onSurface` 呈现。收起时悬停叠加 8% `onSurface`、按下显示 10% 有界涟漪。键盘焦点环用 `secondary`，宽 3、间隔 2；展开后操作项独立反馈。输入框角色为 `Accessible.EditableText`。

Qt 通过 `font`、`inputMethodHints` 和原生文本选择、滚动、输入法来表达编辑行为，不提供 Compose 的文本转换管线或多行模式。文本状态跨布局共享，选区和组字由当前编辑器管理。
