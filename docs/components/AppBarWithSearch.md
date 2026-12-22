# AppBarWithSearch 搜索应用栏

[组件总览](../components.md) · [概览](https://m3.material.io/components/app-bars/overview) · [指南](https://m3.material.io/components/app-bars/guidelines) · [规格](https://m3.material.io/components/app-bars/specs) · [无障碍](https://m3.material.io/components/app-bars/accessibility) · [源码](../../src/components/AppBarWithSearch/AppBarWithSearch.qml)

适用于以搜索为首要入口的页面。复用 [SearchBar](SearchBar.md) 和相同的展开布局，不单独实现编辑、筛选或结果管线。

```qml
import QtQuick
import MD3E.Components as M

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
    M.AppBarWithSearch { width: parent.width; state: searchState; inputField: field }
    M.ExpandedDockedSearchBarWithGap {
        state: searchState; inputField: field
        content: Text { padding: 16; text: "查询：" + query.text }
    }
}
```

## 接口与状态

- Compose Material 3 1.5.0 的 `state`（[SearchBarState](SearchBarState.md)）和 `inputField`（[输入模板](SearchBarDefaults.md)）必填。一个展开状态只绑定一个入口。可选 `navigationIcon`、`actions`、`windowInsets`、`contentPadding` 的插槽和边距格式同 [TopAppBar](TopAppBar.md)。`shape` 为搜索框圆角半径，默认 28；`tonalElevation` 和 `shadowElevation` 默认 0。应用栏底色完全透明时标高作用在搜索框，否则作用在栏上。
- 外栏直角高 64，搜索框高 56，Body Large（16/24），两侧各留 8。扣除两侧操作及间距，剩余宽度不足 312 时铺满，312–624 时宽 312，之后取一半，居中且最多 720。采用官网指南的比例与项目既有上限，不采用 Compose 直接限制到 360–720 的布局。
- `colors.appBarContainerColor` / `scrolledAppBarContainerColor`：`surface` → `surfaceContainer`；`colors.searchBarColors.containerColor` / `scrolledSearchBarContainerColor`：`surfaceContainer` → `surfaceContainerHighest`。`appBarNavigationIconColor` 为 `onSurface`，`appBarActionIconColor` 为 `onSurfaceVariant`。默认没有投影。
- `scrollBehavior` 默认 null。使用 `M.SearchBarDefaults.EnterAlwaysSearchBarScrollBehavior { flickable: list }` 时上滚隐藏，反向即显；可通过 `scrollState` 指定 [SearchBarScrollState](SearchBarScrollState.md)。它与查询的展开状态相互独立。
- Tab 从前按钮进入输入框和尾部操作。输入框保留可编辑文本角色、提示名称、悬停层、按压涟漪、禁用反馈和键盘焦点环。点击、空格、回车或向下键展开；回车提交，Esc 收起。结果及播报由宿主提供。详见 [Search 交互](SearchBar.md)。
