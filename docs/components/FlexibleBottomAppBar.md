# FlexibleBottomAppBar 停靠工具栏

底部通栏提供页面相关操作。公开名称采用 Compose Material 3 **1.5.0** 的 FlexibleBottomAppBar；M3 设计名称为 Docked toolbar。

![标准色两端分散排列与鲜明色固定间距居中排列](../screenshots/Toolbars/Docked.png)

[概览](https://m3.material.io/components/toolbars/overview) · [规格与令牌](https://m3.material.io/components/toolbars/specs) · [指南](https://m3.material.io/components/toolbars/guidelines) · [无障碍](https://m3.material.io/components/toolbars/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary#FlexibleBottomAppBar) · [源码](../../src/components/FlexibleBottomAppBar/FlexibleBottomAppBar.qml) · [组件总览](../components.md)

## 用法

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.FlexibleBottomAppBar {
    width: 400
    M.IconButton {
        Accessible.name: "返回"
        onClick: () => {}
        MaterialSymbol { text: "arrow_back" }
    }
    M.IconButton {
        Accessible.name: "分享"
        onClick: () => {}
        MaterialSymbol { text: "share" }
    }
    M.IconButton {
        Accessible.name: "更多"
        onClick: () => {}
        MaterialSymbol { text: "more_vert" }
    }
}
```

## 公开接口

| 属性 | 类型与默认值 | 说明 |
| --- | --- | --- |
| content | 默认内容列表 | 直接声明 Button、IconButton、TextField 或自定义 Item，不传 Component。 |
| containerColor | color，surfaceContainer | 容器底色。 |
| contentColor | color，按 containerColor 选择 | 标准 surfaceContainer 用 onSurface，鲜明 primaryContainer 用 onPrimaryContainer。其他已知背景按主题配对，如 primary → onPrimary、error → onError；自定义底色请同时指定前景色。 |
| contentPadding | 对象，start/end 16、top/bottom 0 | 逻辑方向内距，来自 BottomAppBarDefaults.flexibleContentPadding。 |
| horizontalArrangement | string / 对象，spaceBetween | spaceBetween、spaceEvenly、spaceAround、start、center、end，或 {spacing, alignment}；alignment 为 Qt.AlignLeft / AlignHCenter / AlignRight，按逻辑起止方向镜像。 |
| expandedHeight | real，64 | 不含安全区的栏高；内容更高时扩高。非正或非有限值使用主题默认高度。 |
| windowInsets | rect，全零 | Qt.rect(左, 上, 右, 下)，宿主传入安全区。 |
| scrollBehavior | [BottomAppBarScrollBehavior](BottomAppBarScrollBehavior.md)，null | 固定或接 Flickable，见 [BottomAppBarDefaults](BottomAppBarDefaults.md)。 |

栏默认高 64 dp、直角、无投影。宿主设置全宽并锚定底部；布局保持垂直居中，不给容器添加悬停层、焦点环或涟漪。操作最小触控目标 48×48 dp。子项由 Qt Quick GridLayout 按声明顺序排列，支持 Repeater 动态增减。按 implicitWidth / implicitHeight 测量，可用 Layout.preferredWidth / preferredHeight 指定首选尺寸；不要对受管理子项写 x、y、width、height 或 anchors。布局在 Qt 的布局阶段更新。

紧凑布局默认两端分散；宽布局可使用 BottomAppBarDefaults.flexibleFixedHorizontalArrangement 居中、间距 32 dp。空间不足时由宿主把尾部动作放入 `DropdownMenu`，组件不会自动创建菜单。避免与底部[短导航栏](ShortNavigationBar.md)同时使用。

## 配色、状态与无障碍

默认 `IconButton` 与 `TextButton` 使用工具栏内容色。默认的 `IconToggleButton` 和 `FilledTonalIconToggleButton` 未选中时透明，选中为 `secondaryContainer / onSecondaryContainer`；在鲜明容器 `primaryContainer` 内，选中改为 `surfaceContainer / onSurface`。`FilledIconButton` 和 `FilledTonalIconButton` 保留自身配色。自定义控件可从父级 `contentColor` 读取前景色。

交互反馈复用子组件：悬停层 8%、键盘焦点 10% 状态层及 3 dp 外焦点环、按下 10% 涟漪；禁用内容 38%。不要给整栏降低 opacity。工具栏角色为 Accessible.ToolBar，子操作必须有名称。Tab / Shift+Tab 和左右方向键移动，空格 / 回车激活；方向键不截获文本编辑器。收起时，只有底部留白被裁切则操作仍可用；裁切到操作行后禁用并移出可访问焦点，回到屏内不主动夺取焦点。

## 差异与限制

QML 内容列表对应 Compose RowScope，内距和排列为 Qt 可表达的数据对象，windowInsets 由宿主传入。标准前景按 Compose `contentColorFor(surfaceContainer)` 取 `onSurface`。不实现 Android 系统安全区推断或嵌套滚动事件消费链。读屏开启时，宿主应移除 scrollBehavior，保证操作可达。未用真实读屏软件验证。
