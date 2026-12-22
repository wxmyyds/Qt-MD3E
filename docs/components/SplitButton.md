# SplitButton 拆分按钮

[返回组件总览](../components.md) · [SplitButton.qml](../../src/components/SplitButton/SplitButton.qml)

主段直接执行高频操作，尾段展开相关选项，例如「发送」与「定时发送」。如需并列展示多个同级操作，请使用 [ButtonGroup](ButtonGroup.md)。

官方依据（Material Design 3 Expressive）：[概览](https://m3.material.io/components/split-button/overview) · [使用指南](https://m3.material.io/components/split-button/guidelines) · [规格与令牌](https://m3.material.io/components/split-button/specs) · [无障碍](https://m3.material.io/components/split-button/accessibility) · [动效](https://m3.material.io/styles/motion/overview)

## 用法

```qml
import QtQuick
import MD3E.Components as M

M.SplitButton {
    text: "发送"
    iconName: "send"
    menuText: "更多发送选项"
    items: [
        { text: "定时发送", iconName: "schedule" },
        { text: "保存草稿", iconName: "draft" }
    ]
    onClicked: console.log("立即发送")
    onTriggered: path => console.log(items[path[0]].text)
}
```

## 公开接口

| 接口 | 默认值与行为 |
| --- | --- |
| `text`、`menuText` | 必填，均为非空单行文字。前者是主操作名称，后者说明尾段有哪些相关选项，也是菜单的无障碍名称。 |
| `iconName`、`iconOnly` | 默认空字符串和 `false`。提供图标后显示图文；仅图标模式要求图标和文字都非空。 |
| `items` | 必填，非空数组。结构、禁用、预选、分组和级联规则见 [Menu](Menu.md)。 |
| `variant`、`size` | 默认 `filled`、`small`。也支持 `tonal`、`outlined`、`elevated`；尺寸见下表。 |
| `spacing: real` | 两段之间的间隔，默认取 `Appearance.splitButton.spacing`（2 dp），要求非负有限值，RTL 同步镜像。 |
| `menuVariant`、`selectionMode` | 默认 `standard`、`action`；也可设为 `vibrant` 及 `single`、`multiple`。选择不会改写主操作。 |
| `clicked()`、`triggered(path)` | 前者只由主段发出；后者只由菜单叶项发出，路径是从零开始的索引数组。 |
| `open()`、`close()` | 打开或关闭内置菜单。操作和单选激活后关闭，多选保持展开。 |
| `expanded`、`selectedPaths` | 只读。菜单可见时（含退出动画）为展开；选中路径在重新打开时保留，替换数组或改变选择模式后重置。 |
| `valid`、`rtl`、`sizeToken` | 只读。配置无效时默认隐藏且禁止输入。隐藏、禁用或替换菜单数据时关闭菜单。 |

## 尺寸与视觉状态

以下为逻辑像素。每段的操作目标至少 48 × 48，两段默认相距 2。外角为半高，内角仅在该段悬停、键盘聚焦或按下时增大。展开时尾段内角变为半高，图标从偏向接缝的位置移到正中。

| 尺寸 | 高 | 主段起始 / 末尾留白 | 主图标 / 图文间距 | 文字样式 | 尾段宽 / 箭头 / 偏移量 | 内角静止 / 交互 |
| --- | ---: | --- | --- | --- | --- | --- |
| extraSmall | 32 | 12 / 10 | 20 / 4 | labelLarge | 48 / 22 / 1 | 4 / 8 |
| small | 40 | 16 / 12 | 20 / 8 | labelLarge | 48 / 22 / 1 | 4 / 12 |
| medium | 56 | 24 / 24 | 24 / 8 | titleMedium | 56 / 26 / 2 | 4 / 12 |
| large | 96 | 48 / 48 | 32 / 12 | headlineSmall | 96 / 38 / 3 | 8 / 20 |
| extraLarge | 136 | 64 / 64 | 40 / 16 | headlineLarge | 136 / 50 / 6 | 12 / 20 |

- 两段沿用普通 [Button](Button.md) 的容器与内容色：填充为 `primary / onPrimary`，色调为 `secondaryContainer / onSecondaryContainer`，描边为透明底、`primary` 内容和 `outlineVariant` 描边，抬升为 `surfaceContainerLow / primary`。填充样式不绘制悬停投影；色调样式悬停由 Level 0 升至 Level 1，抬升样式静止为 Level 1、悬停升至 Level 2。焦点和按下回到静止等级。两段分别响应各自状态，不互相抬升。禁用时沿用 Button 的禁用色，不绘制投影或交互反馈。
- 可统一覆盖 `containerColor`、`contentColor`、`outlineColor`、`stateLayerColor`、`rippleColor`、`focusIndicatorColor` 和 `shadowColor`。尾段展开不切换配色，仅叠加 10% 状态层。悬停 8%、键盘聚焦 10%，按下的有界涟漪与状态层不叠加。
- 两段使用共享按钮表面的圆角动效。箭头向内旋转 180°，关闭时反向复位，RTL 镜像。按官方标准动效方案，本库选用快速空间曲线（350 ms）。间距、尺寸与旋转参数见 `Appearance.splitButton`，主段排版和图标见 `Appearance.button`。无需可选动画模块。

## 交互与无障碍

- Tab 依次访问主段、尾段，Shift+Tab 反向；空格、Return 或数字键盘 Enter 激活。尾段也支持上下方向键打开。菜单内沿用 Menu 的导航、查找、级联和 Esc 逐级关闭，关闭后焦点回到可用的尾段。
- 两段分别使用按钮角色。仅图标的主段和尾段使用 [Tooltip](Tooltip.md) 提示，菜单展开时隐藏。尾段用可翻译的无障碍描述表示展开或收起，兼容 Qt 6.8。
- 菜单优先对齐尾段的可见背景，间隔 4，不随按下点移动。空间不足时沿用 Menu 的翻侧和窗口限界；独立 Menu 的按下点定位不变。

## Gallery 与限制

Gallery 的「拆分按钮」页可更改尺寸、配色、内容、菜单样式、选择模式、启用和 RTL，并分别显示主操作和菜单结果。主段吸收额外宽度，不换行，建议使用一两个词的短标签；窗口过窄时由宿主提供横向滚动，Gallery 也可收起属性面板。图标依赖 Material Symbols Rounded 字体。尚未使用真实读屏软件验证播报。
