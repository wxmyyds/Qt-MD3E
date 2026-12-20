# FloatingActionButtonMenu 悬浮操作菜单

[返回组件总览](../components.md) · [FloatingActionButtonMenu.qml](../../src/components/FloatingActionButtonMenu/FloatingActionButtonMenu.qml)

将同一主操作下的 2～6 个选择收在一个 [FloatingActionButton](FloatingActionButton.md) 中，例如新建不同类型的文件。只有一个操作时直接用 FAB；不要从 Extended FAB 打开此菜单。

官方依据（Material Design 3 Expressive）：[概览](https://m3.material.io/components/fab-menu/overview) · [使用指南](https://m3.material.io/components/fab-menu/guidelines) · [规格与令牌](https://m3.material.io/components/fab-menu/specs) · [无障碍](https://m3.material.io/components/fab-menu/accessibility)

## 用法

```qml
import QtQuick
import MD3E.Components as M

M.FloatingActionButtonMenu {
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    anchors.margins: 16
    text: "新建"
    closeText: "关闭新建菜单"
    iconName: "add"
    actions: [
        { text: "文档", iconName: "description" },
        { text: "电子表格", iconName: "table_chart", enabled: false },
        { text: "文件夹", iconName: "create_new_folder" }
    ]
    onTriggered: index => console.log(actions[index].text)
}
```

## 公开接口

- `text`、`iconName` 和 `actions` 必填。入口文字须为非空单行文本，同时作为无障碍名称和收起态的 [Plain Tooltip](Tooltip.md)；`closeText` 是展开后关闭按钮的名称，默认为可翻译的“Close menu”。
- `actions` 是按从上到下排列的数组。每项要求非空单行 `text`，可选 `iconName` 和布尔值 `enabled`（默认启用）。建议使用易于辨识的图标。请替换整个数组更新内容，不要原地修改成员；替换数组会关闭已打开的菜单。
- `open()` 要求入口有效、启用、可见且已接入窗口；`close()` 请求关闭。只读 `expanded` 表示目标展开状态，开始收起即为假。激活操作后开始关闭，并发出一次 `triggered(int index)`，索引从 0 开始，包含禁用项的位置。取消不发送该信号。
- `valid` 只读，配置无效时默认隐藏且不接受操作。隐藏或禁用宿主会关闭菜单。

## 尺寸与布局

入口沿用普通 FAB 的 `size`（`fab`、默认 `medium`、`large`）和六种 `variant`（默认 `primaryContainer`）。三档边长为 56、80、96，图标为 24、28、36，圆角为 16、20、28。下文尺寸单位为 Qt 逻辑像素。

入口以顶部尾角为锚点变成直径 56 的圆形关闭按钮，图标 20。菜单项使用 [Button](Button.md) 的中号圆形样式：高 56、图标 24、图文间距 8、两侧内边距各 24，文字为 `titleMedium`。项宽随内容变化，项间距 4，最下项与关闭按钮相隔 8。

宿主应把菜单放在滚动区域之外的底部尾侧，建议边距 16，大窗口 24。使用 `LayoutMirroring` 镜像锚点、菜单对齐和图文顺序。高度不足时列表在固定的关闭按钮后方滚动。键盘聚焦项自动滚到关闭按钮上方；点击关闭按钮不会激活后方操作。请为至少一项留出上方空间，并确保最宽的单行标签能放进窗口。

## 配色与状态

只读 `colorSet` 给出入口色系。默认配色随 `Theme.colors` 的浅色和深色主题更新。

| 入口配色 | 菜单项容器 / 内容 | 关闭按钮容器 / 内容 |
| --- | --- | --- |
| `primary`、`primaryContainer` | `primaryContainer` / `onPrimaryContainer` | `primary` / `onPrimary` |
| `secondary`、`secondaryContainer` | `secondaryContainer` / `onSecondaryContainer` | `secondary` / `onSecondary` |
| `tertiary`、`tertiaryContainer` | `tertiaryContainer` / `onTertiaryContainer` | `tertiary` / `onTertiary` |

可分别覆盖 `itemContainerColor`、`itemContentColor`、`closeContainerColor`、`closeContentColor`。尺寸与动画由 `Appearance.fabMenu`、普通 FAB 和中号 Button 的令牌控制，无需可选 `MD3E.Animation` 模块。

入口与关闭按钮保留 FAB 阴影，展开的操作项在所有状态下均不绘制阴影。官方菜单项令牌指定悬停层级 4、聚焦和按下层级 3；本库依据[标高说明](https://m3.material.io/styles/elevation)和[菜单项状态图](https://m3.material.io/components/fab-menu/specs)，不将这些层级直接转换为外投影。

悬停和聚焦分别使用 8%、10% 状态层，键盘聚焦显示焦点环，按下仅显示 10% 有界涟漪；禁用项使用按钮的禁用颜色，不响应激活。

## 交互与无障碍

- 点击或触摸入口打开，焦点留在同一个关闭按钮。Tab / 下方向键从首项向下循环，Shift+Tab / 上方向键反向循环，跳过禁用项。空格、Return 或数字键盘 Enter 激活。Esc、点击关闭按钮或菜单外部均可取消；弹层不压暗背景，外部点击不穿透。关闭后可用的入口重新获得焦点。
- 入口和操作项各自使用按钮角色，装饰图标不单独朗读。Qt 6.8 的 QML Accessible 未提供独立的 `expanded` 属性，入口通过可翻译的 `Accessible.description` 描述展开或收起状态。
- 入口变形时同步调整尺寸、圆角、容器与图标颜色和图标大小，进度过半时切换图标。菜单项自下向上依次从尾侧展开宽度并独立淡入；关闭时自上向下收窄并淡出。各行位置和高度保持不变，图文沿尾侧对齐，不随宽度缩放。RTL 时尾侧在左边。
- `Appearance.fabMenu.staggerMotion` 控制错峰进度（SlowEffects，默认 300 ms），`itemMotion` 控制入口变形和每项宽度（FastSpatial，350 ms），`effectsMotion` 控制每项不透明度（FastEffects，150 ms）。这些时长分别作用于重叠运行的动画，不是整个菜单的开合时长。

## Gallery 与限制

Gallery 的「FAB Menu 悬浮操作菜单」页可切换 2～6 项、禁用第二项、RTL、入口尺寸、配色与启用状态。选择操作后查看页面反馈，缩短窗口可检查滚动和焦点。

组件不负责页面跳转或目标页面的容器变换。
