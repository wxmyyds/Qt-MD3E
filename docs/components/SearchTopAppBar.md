# SearchTopAppBar 搜索应用栏

[组件总览](../components.md) · [概览](https://m3.material.io/components/app-bars/overview) · [指南](https://m3.material.io/components/app-bars/guidelines) · [规格](https://m3.material.io/components/app-bars/specs) · [无障碍](https://m3.material.io/components/app-bars/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [源码](../../src/components/SearchTopAppBar/SearchTopAppBar.qml)

![搜索应用栏：默认居中、自适应起始对齐和滚动后的限宽末端对齐](../screenshots/SearchBar/AppBar.png)

适用于以搜索为首要入口的页面。复用 [SearchBar](SearchBar.md) 和相同的展开布局，不单独实现编辑、筛选或结果管线。

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Theme

Item {
    width: 480; height: 420
    M.SearchBarState { id: searchState }
    QtObject { id: query; property string text: "" }
    Component {
        id: field
        M.SearchBarDefaults.InputField {
            textFieldState: query; searchBarState: searchState
            placeholder: Text { text: "搜索文件" }
            onSearch: text => console.log(text)
        }
    }
    M.SearchTopAppBar { width: parent.width; state: searchState; inputField: field }
    M.ExpandedDockedSearchBarWithGap {
        state: searchState; inputField: field
        content: Text { padding: 16; color: Theme.colors.onSurface; text: "查询：" + query.text }
    }
}
```

## 接口与状态

- Compose Material 3 1.5.0 的 `state`（[SearchBarState](SearchBarState.md)）和 `inputField`（[输入模板](SearchBarDefaults.md)）必填。一个展开状态只绑定一个入口。可选 `navigationIcon`、`actions`、`windowInsets`、`contentPadding` 的插槽和边距格式同 [TopAppBar](TopAppBar.md)。`shape` 为搜索框圆角半径，默认 28；`tonalElevation` 和 `shadowElevation` 默认 0。应用栏底色完全透明时标高作用在搜索框，否则作用在栏上。
- 外栏直角高 64，搜索框高 56，Body Large（16/24），两侧各留 8。`searchBarWidth` 默认为 [SearchBarWidth.Bounded](SearchBarWidth.md)，按剩余宽度布置，最多 720 dp。可传 `M.SearchBarWidth.adaptive(maxWidth)`。`searchBarHorizontalAlignment: int` 默认为 `Qt.AlignHCenter`；`Qt.AlignLeft` / `Qt.AlignRight` 表示逻辑起始 / 末端，随 RTL 镜像。
- `colors` 默认为 [SearchBarDefaults.searchTopAppBarColors()](SearchTopAppBarColors.md)。`colors.appBarContainerColor` / `scrolledAppBarContainerColor`：`surface` → `surfaceContainer`；`colors.searchBarColors.containerColor` / `scrolledSearchBarContainerColor`：`surfaceContainer` → `surfaceContainerHighest`。`appBarNavigationIconColor` 为 `onSurface`，`appBarActionIconColor` 为 `onSurfaceVariant`。默认没有投影。
- `scrollBehavior` 默认 null。使用 `M.SearchBarDefaults.EnterAlwaysSearchBarScrollBehavior { flickable: list }` 时上滚隐藏，反向即显；可通过 `scrollState` 指定 [SearchBarScrollState](SearchBarScrollState.md)。它与查询的展开状态相互独立。
- Tab 从前按钮进入输入框和尾部操作。输入框保留可编辑文本角色、提示名称、悬停层、按压涟漪、禁用反馈和键盘焦点环。点击、空格、回车或向下键展开；回车提交，Esc 收起。结果及播报由宿主提供。详见 [Search 交互](SearchBar.md)。
