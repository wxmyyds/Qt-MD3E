# TopAppBar 小型应用栏

[组件总览](../components.md) · [概览](https://m3.material.io/components/app-bars/overview) · [指南](https://m3.material.io/components/app-bars/guidelines) · [规格](https://m3.material.io/components/app-bars/specs) · [无障碍](https://m3.material.io/components/app-bars/accessibility) · [C++ 实现](../../src/components/TopAppBar/TopAppBar.h)

![顶部应用栏：起始对齐、居中、内容滚动后的固定栏](../screenshots/TopAppBar/Compact.png)

小型栏显示当前页面标题、导航入口和少量常用操作。居中标题可使用 [CenterAlignedTopAppBar](CenterAlignedTopAppBar.md)。较长的标题可用[中型](MediumFlexibleTopAppBar.md)或[大型](LargeFlexibleTopAppBar.md)灵活栏；以搜索为入口时用 [SearchTopAppBar](SearchTopAppBar.md)。

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.TopAppBar {
    width: 400
    title: Text { text: "我的文件" }
    subtitle: Text { text: "本地" }
    navigationIcon: M.IconButton {
        Accessible.name: "返回"
        onClick: () => console.log("返回")
        MaterialSymbol { text: "arrow_back" }
    }
    actions: M.IconButton {
        Accessible.name: "排序"
        onClick: () => console.log("排序")
        MaterialSymbol { text: "sort" }
    }
}
```

## 标题栏共用接口

按 [Compose Material 3](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) 1.5.0，内容参数使用 QML 的 `Component` 插槽。尺寸单位为逻辑像素。宿主设置宽度，高度通常使用 `implicitHeight`，固定高度会阻止随滚动收缩。

| 参数 | 默认值与用法 |
| --- | --- |
| `title` | 必填，直接放 `Text` 自动应用对应标题样式和无障碍角色。也可提供带自身尺寸和标签的图片或标志。 |
| `subtitle` | 可选，默认 null。小型栏标题和副标题各一行，过长末尾省略。 |
| `navigationIcon`、`actions` | 可选，默认空。前者通常为返回或菜单按钮，后者可用单个按钮或 `Row`。建议最多两个标准图标按钮，使用填充或色调按钮时只放一个。 |
| `titleHorizontalAlignment` | 默认 `Qt.AlignLeft` 表示起始侧，随 RTL 镜像；`Qt.AlignHCenter` 相对整栏居中；若会遮挡操作，先向空闲侧移位，仅在剩余宽度不足时省略。 |
| `expandedHeight` | 小型默认 64，有无副标题相同。灵活栏默认值见各自页面。 |
| `windowInsets` | `Qt.rect(左, 上, 右, 下)`，默认全零，安全区由宿主传入。 |
| `contentPadding` | 额外内边距，格式同上，默认全零，灵活栏也支持。 |
| `colors` | [TopAppBarColors](TopAppBarColors.md)，默认由 `TopAppBarDefaults.topAppBarColors()` 创建。 |
| `scrollBehavior` | 默认 null，不跟随滚动。可绑定 [TopAppBarDefaults](TopAppBarDefaults.md) 中的行为。 |

## 布局、状态和辅助技术

- 小型标题 Title Large（22/28），副标题 Label Medium（12/16）。起始图标和尾部操作距外侧 4，图标 24、目标至少 48，头像建议 32。无前图标时标题距起始侧 16。使用 `LayoutMirroring` 镜像布局，方向性图标由宿主选择。
- 直角，无默认投影。`containerColor` 为 `surface`；滚动后 `scrolledContainerColor` 为 `surfaceContainer`。官网滚动标高令牌为 level 2，但指南明确用填色而非阴影分隔正文。填色使用主题 DefaultEffects。`titleContentColor`、`navigationIconContentColor` 为 `onSurface`，`subtitleContentColor`、`actionIconContentColor` 为 `onSurfaceVariant`。默认映射集中在 `Appearance.appBar`。
- 应用栏是 `Accessible.ToolBar`，标题文字是 `Accessible.Heading`，未指定无障碍名称时随标题全文更新。Tab 按导航入口、尾部操作的顺序移动，Shift+Tab 反向；空格或回车激活。图标按钮应提供准确的 `Accessible.name`；悬停状态层、按压涟漪、键盘焦点环和禁用反馈由 [IconButton](IconButton.md) 提供。自定义插槽自行提供交互及无障碍语义。
