# SearchBar 搜索条

[组件总览](../components.md) · [源码](../../src/components/SearchBar/SearchBar.qml) · [Gallery 示例](../../tools/gallery/SearchExample.qml)

搜索条是当前视图内的搜索入口。使用 M3 Expressive 的 Contained 样式：展开后，输入框保持胶囊形，建议或结果显示在下方。宿主提供数据、过滤、历史和选择行为。不包含基线分隔式搜索或全局搜索应用栏。

依据：[Overview](https://m3.material.io/components/search/overview)、[Guidelines](https://m3.material.io/components/search/guidelines)、[Specs](https://m3.material.io/components/search/specs)、[Accessibility](https://m3.material.io/components/search/accessibility)、[Compose Material 3 1.5.0 源码包](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) 中的 `SearchBar.kt`。

## 用法

一个入口配一个展开布局。两处使用同一 [SearchBarState](SearchBarState.md)、同一个输入模板和同一份文本状态。下面的例子用回车提交，点击结果写回并收起；按 Esc 也可收起。

```qml
import QtQuick
import MD3E.Components as M

Item {
    id: page
    width: 520; height: 420
    property string submitted: ""
    M.SearchBarState { id: searchState }
    QtObject { id: query; property string text: "" }
    Component {
        id: editor
        M.SearchBarDefaults.InputField {
            searchBarState: searchState
            textFieldState: query
            placeholder: Text { text: "搜索文件" }
            onSearch: text => page.submitted = text
            leadingIcon: M.IconButton {
                variant: "standard"
                text: "返回"
                iconName: "arrow_back"
                visible: searchState.targetValue === M.SearchBarState.Expanded
                onClicked: searchState.animateToCollapsed()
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
        content: M.List {
            id: results
            implicitHeight: contentHeight
            model: ["会议记录", "会议日程", "工作计划"].filter(name => name.includes(query.text))
            Accessible.name: "搜索结果，共 " + count + " 条"
            delegate: M.ListItem {
                required property string modelData
                text: modelData
                containerColor: "transparent"
            }
            onActivated: index => {
                query.text = results.model[index]
                searchState.animateToCollapsed()
            }
        }
    }
}
```

用 [ExpandedFullScreenContainedSearchBar](ExpandedFullScreenContainedSearchBar.md) 可替换示例中的 [ExpandedDockedSearchBarWithGap](ExpandedDockedSearchBarWithGap.md)。响应式页面用一个 Loader 切换这两个布局，将文本和业务状态放在 Loader 外。Gallery 以 600 dp 为窗口宽度分界；桌面预览主窗口最小宽度为 900，可在属性面板选择「全屏」。

## 公开接口与外观

| 参数 | 类型与默认行为 |
| --- | --- |
| `state` | 必填 `SearchBarState`，关联入口与展开布局，不是 Qt 的命名状态字符串。 |
| `inputField` | 必填 `Component`。推荐 [SearchBarDefaults.InputField](SearchBarDefaults.md)。收起与展开分别实例化，因此不要在委托内保存业务状态。 |
| `shape` | 圆角半径，默认 28。Qt 用逻辑像素半径表达圆角形状。 |
| `colors.containerColor` | 默认 `surfaceContainerHigh`。建议搭配 `surface` 或 `surfaceContainerLowest` 背景，避免相邻层级对比过低。 |
| `tonalElevation`、`shadowElevation` | 默认均为 0。前者仅对 `surface` 叠加色调，后者显式设置正值才绘制阴影。官网标高令牌为 Level 3，但状态图、Overview 和 Compose 默认值不要求可见投影。 |

尺寸与配色集中在 [Appearance.search](../../src/theme/Appearance.qml)。默认高 56，建议宽 360–720，较窄时可随可用宽度缩小。宿主负责收起时的两侧 24 边距，展开时缩至 12。字体、状态层和图标见[输入框](SearchBarDefaults.md)。展开与收起采用主题 FastSpatial，结果单独淡入淡出。禁用或隐藏入口会关闭当前展开层。

## 交互与无障碍

点击或触摸输入框，或通过 Tab 聚焦后按空格、回车、向下键打开。输入中按回车触发 `onSearch`，查询文字保留，焦点进入结果区；向下键可直接进入建议。Tab / Shift+Tab 在操作项间移动，列表方向键由 [List](List.md) 处理。返回按钮由宿主提供；Esc 或返回键默认收起。输入法正在组字时不截获编辑按键。

使用简短的提示文字作为输入框无障碍名称。给交互图标提供描述，装饰图标忽略播报。结果用可访问列表呈现，宿主在内容改变时通知辅助技术；Gallery 使用 `Accessible.announce`。未用真实读屏器验证，未实现 Android 预测性返回手势。
