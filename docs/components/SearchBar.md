# SearchBar 搜索条

[组件总览](../components.md) · [源码](../../src/components/SearchBar/SearchBar.cpp) · [Gallery 示例](../../tools/gallery/SearchExample.qml)

![收起的搜索入口和输入框，左浅右深](../screenshots/SearchBar/Entry.png)

搜索条是当前视图内的搜索入口。宿主提供数据、过滤、历史和选择行为。需要把搜索条放在导航和操作按钮之间时，使用 [SearchTopAppBar](SearchTopAppBar.md)。

依据：[Overview](https://m3.material.io/components/search/overview)、[Guidelines](https://m3.material.io/components/search/guidelines)、[Specs](https://m3.material.io/components/search/specs)、[Accessibility](https://m3.material.io/components/search/accessibility)、[Compose Material 3 1.5.0 源码包](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) 中的 `SearchBar.kt`。

## 用法

一个入口配一个展开布局。两处使用同一 [SearchBarState](SearchBarState.md)、同一个输入模板和同一份文本状态。下面的例子用回车提交，点击结果写回并收起；按 Esc 也可收起。

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

Item {
    id: page
    width: 520; height: 420
    property string submitted: ""
    M.SearchBarState { id: searchState }
    QtObject { id: query; property string text: "" }
    Component {
        id: editor
        M.SearchBarInputField {
            searchBarState: searchState
            textFieldState: query
            placeholder: Text { text: "搜索文件" }
            onSearch: text => page.submitted = text
            leadingIcon: M.IconButton {
                id: action
                readonly property bool expanded: searchState.targetValue === M.SearchBarState.Expanded
                Accessible.name: expanded ? "返回" : "搜索"
                onClick: () => expanded ? searchState.animateToCollapsed() : searchState.animateToExpanded()
                MaterialSymbol { text: action.expanded ? "arrow_back" : "search" }
            }
        }
    }
    M.SearchBar {
        x: 24; y: 24; width: parent.width - 48
        state: searchState
        inputField: editor
    }
    M.ExpandedDockedSearchBarWithGap {
        state: searchState
        inputField: editor
        content: ListView {
            id: results
            implicitHeight: contentHeight
            model: ["会议记录", "会议日程", "工作计划"].filter(name => name.includes(query.text))
            Accessible.name: "搜索结果，共 " + count + " 条"
            delegate: M.ListItem {
                id: suggestion
                required property string modelData
                width: results.width
                content: Text { text: suggestion.modelData }
                colors: M.ListItemDefaults.colors({ containerColor: "transparent" })
                onClick: () => {
                    query.text = suggestion.modelData
                    searchState.animateToCollapsed()
                }
            }
        }
    }
}
```

## 选择展开布局

| 布局 | 输入框与结果 | 场景 |
| --- | --- | --- |
| [ExpandedDockedSearchBar](ExpandedDockedSearchBar.md) | 一体式容器，水平分隔线 | 宽窗口，结果区最高为窗口高的 2/3 |
| [ExpandedDockedSearchBarWithGap](ExpandedDockedSearchBarWithGap.md) | 胶囊与结果区相距 2 dp | 宽窗口，结果区最高为窗口高的 1/2 |
| [ExpandedFullScreenSearchBar](ExpandedFullScreenSearchBar.md) | 顶部 72 dp 输入区，带分隔线 | 紧凑窗口，结果占余下空间 |
| [ExpandedFullScreenContainedSearchBar](ExpandedFullScreenContainedSearchBar.md) | 胶囊保持独立，不绘制分隔线 | 紧凑窗口，结果占余下空间 |

可以用 `Loader` 在响应式布局中切换展开组件。将查询及业务状态放在 `Loader` 外，同一时刻只挂载一个展开组件。Gallery 示例的自动布局按搜索预览区宽度切换：小于 600 逻辑像素时全屏，否则停靠。这个阈值由示例设置，不是 `SearchBar` 的默认行为。

## 公开接口与外观

| 参数 | 类型与默认行为 |
| --- | --- |
| `state` | 必填 `SearchBarState`，关联入口与展开布局，不是 Qt 的命名状态字符串；此组件内不应再将 `state` 用作原生状态机名称。 |
| `inputField` | 必填 `Component`。推荐 [SearchBarInputField](SearchBarDefaults.md)。收起与展开分别实例化，因此不要在委托内保存业务状态。 |
| `shape` | 圆角半径，默认 28。Qt 用逻辑像素半径表达圆角形状。 |
| `colors` | [SearchBarColors](SearchBarColors.md)，默认 `SearchBarDefaults.colors()`；`containerColor` 为 `surfaceContainerHigh`。建议搭配 `surface` 或 `surfaceContainerLowest` 背景，避免相邻层级对比过低。 |
| `tonalElevation`、`shadowElevation` | 默认均为 0。前者仅对 `surface` 叠加色调，后者显式设置正值才绘制阴影。官网标高令牌为 Level 3，但状态图、Overview 和 Compose 默认值不要求可见投影。 |

尺寸与配色集中在 [Appearance.search](../../src/theme/Appearance.cpp)。默认高 56，建议宽 360–720，较窄时可随可用宽度缩小。宿主负责收起时的两侧 24 边距，停靠展开时通常缩至 12。字体、状态层和图标见[输入框](SearchBarDefaults.md)。展开与收起采用主题 FastSpatial，结果单独淡入淡出。禁用或隐藏入口会关闭当前展开层。

## 交互与无障碍

点击或触摸输入框，或通过 Tab 聚焦后按空格、回车、向下键打开。输入中按回车触发 `onSearch`，查询文字保留，焦点进入结果区；向下键可直接进入建议。Tab / Shift+Tab 在操作项间移动，列表内的方向键和选择由结果模板处理。返回按钮由宿主提供；Esc 或返回键默认收起。输入法正在组字时不截获编辑按键。

使用简短的提示文字作为输入框无障碍名称。给交互图标提供描述，装饰图标忽略播报。结果用可访问列表呈现，宿主在内容改变时可用 `Accessible.announce` 通知辅助技术。未用真实读屏器验证，未实现 Android 预测性返回手势。
