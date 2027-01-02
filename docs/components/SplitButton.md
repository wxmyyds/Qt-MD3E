# SplitButtonLayout 拆分按钮

[组件总览](../components.md) · [概览](https://m3.material.io/components/split-button/overview) · [指南](https://m3.material.io/components/split-button/guidelines) · [规格与令牌](https://m3.material.io/components/split-button/specs) · [无障碍](https://m3.material.io/components/split-button/accessibility) · [Compose Material 3 1.5.0](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [AndroidX 源码](https://github.com/androidx/androidx/blob/81a15b38f0c7/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/SplitButton.kt)

主段直接执行操作，尾段提供相关选项。两个区域分别响应点击、聚焦、禁用与涟漪，不能把它们合成单一点击目标。

![填充、色调、抬升和描边组合，右下为选中的尾段](../screenshots/SplitButton/Variants.png)

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.SplitButtonLayout {
    id: split
    property bool expanded: false
    leadingButton: M.SplitButtonLeadingButton {
        onClick: () => console.log("Send")
        Text { text: qsTr("Send") }
    }
    trailingButton: M.SplitButtonTrailingButton {
        Accessible.name: qsTr("Send options")
        checked: split.expanded
        onCheckedChange: next => split.expanded = next
        MaterialSymbol { text: split.expanded ? "keyboard_arrow_up" : "keyboard_arrow_down" }
    }
}
```

## 插槽与默认值

`leadingButton` 和 `trailingButton` 均为必填 `Component`；`spacing` 默认 2 dp。填充款使用 `SplitButtonLeadingButton` 和 `SplitButtonTrailingButton`。其他款式在 `SplitButton` 后加入 `Tonal`、`Elevated` 或 `Outlined`，完整类型名见 [SplitButtonDefaults](SplitButtonDefaults.md)。配色、标高和文字样式继承对应的 [Button](Button.md)。菜单由宿主通过 [DropdownMenu 或 DropdownMenuPopup](Menu.md) 组合，关闭时同步尾段选中态。

两段均接受 `enabled`、`minContainerHeight`、`shapes: SplitButtonShapes`、`colors: ButtonColors`、`elevation: ButtonElevation`、`border`、`contentPadding`、`interactionSource` 与默认 `content`。主段用 `onClick`，尾段可选 `onClick` 或 `checked` 加 `onCheckedChange`。按下改变接缝圆角，选中尾段变成全圆角；图标按非对称圆角作光学偏移。Tab 分别聚焦两段，Space 或 Enter 激活。尾段图标要有 `Accessible.name`，RTL 时起止方向镜像。

![拆分按钮从 XS 到 XL](../screenshots/SplitButton/Sizes.png)

| 高度 | 主段图标 | 尾段宽 / 图标 | 接缝半径 → 按下 |
| ---: | ---: | --- | --- |
| 32 | 20 | 48 / 22 | 4 → 8 |
| 40 | 20 | 48 / 22 | 4 → 12 |
| 56 | 24 | 56 / 26 | 4 → 12 |
| 96 | 32 | 96 / 38 | 8 → 20 |
| 136 | 40 | 136 / 50 | 12 → 20 |

尾段内距为零，点击热区至少 48 dp。多余宽度分给主段；容器过窄时由宿主换行或提供横向滚动。[形状字段](SplitButtonShapes.md) · [场景源码](../../tools/screenshots/SplitButton/Variants.qml)
