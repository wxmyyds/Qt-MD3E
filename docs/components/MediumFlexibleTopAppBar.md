# MediumFlexibleTopAppBar 中型灵活应用栏

[组件总览](../components.md) · [概览](https://m3.material.io/components/app-bars/overview) · [指南](https://m3.material.io/components/app-bars/guidelines) · [规格](https://m3.material.io/components/app-bars/specs) · [无障碍](https://m3.material.io/components/app-bars/accessibility) · [C++ 实现](../../src/components/MediumFlexibleTopAppBar/MediumFlexibleTopAppBar.h)

![中型和大型灵活栏的单标题与双标题布局，末行为折叠状态](../screenshots/TopAppBar/Flexible.png)

双行结构，上排放导航和操作，下排突出页面标题。`title` 必填，`subtitle` 默认 null。展开时标题 Headline Medium（28/36），副标题 Label Large（14/20），距左右各 16 dp，末行基线距底部目标为 24 dp；垂直空间不足时缩小底部留白。`expandedHeight` 默认 112，有副标题时 136；多行内容可进一步增高。`collapsedHeight` 默认 64，收起后使用小型栏排版。

```qml
import QtQuick
import MD3E.Components as M

M.MediumFlexibleTopAppBar {
    width: 400
    title: Text { text: "我的文件" }
    subtitle: Text { text: "本地" }
    titleHorizontalAlignment: Qt.AlignHCenter
}
```

- `navigationIcon`、`actions`、`titleHorizontalAlignment`、`windowInsets`、`contentPadding`、`colors` 和 `scrollBehavior` 同 [TopAppBar](TopAppBar.md)。默认起始对齐，支持居中及 RTL。
- 默认直角无投影，滚动后从 `surface` 变为 `surfaceContainer`。标题和前图标用 `onSurface`，副标题和尾图标用 `onSurfaceVariant`。按钮的悬停、涟漪、键盘焦点环和禁用反馈沿用 [IconButton](IconButton.md)，Tab 导航，回车或空格激活。
- 不传行为时保持展开。配合 [TopAppBarExitUntilCollapsedScrollBehavior](TopAppBarDefaults.md) 时随滚动收起，回顶展开。展开标题按折叠比例线性淡出，紧凑标题按贝塞尔曲线 `(0.8, 0, 0.8, 0.15)` 淡入。各自按透明度 0.5 阈值控制无障碍可见性。模板会实例化两次，业务状态请放在模板之外。
