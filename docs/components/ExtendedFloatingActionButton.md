# ExtendedFloatingActionButton 扩展悬浮操作按钮

[组件总览](../components.md) · [概览](https://m3.material.io/components/extended-fab/overview) · [指南](https://m3.material.io/components/extended-fab/guidelines) · [规格与令牌](https://m3.material.io/components/extended-fab/specs) · [无障碍](https://m3.material.io/components/extended-fab/accessibility) · [Compose Material 3 1.5.0](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [AndroidX 源码](https://github.com/androidx/androidx/blob/81a15b38f0c7/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/FloatingActionButton.kt)

用简短文字说明主操作，适合仅凭图标难以识别的场景。每行左侧为展开，右侧为收起。

![基础、Small、Medium、Large 四种扩展 FAB](../screenshots/ExtendedFloatingActionButton/Variants.png)

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.SmallExtendedFloatingActionButton {
    expanded: true
    onClick: () => console.log("Compose")
    icon: MaterialSymbol { text: "edit" }
    text: Text { text: qsTr("Compose") }
}
```

| 类型 | 高 / 圆角 | 图标 / 图文间距 | 起始 / 末端内距 | 排版 |
| --- | --- | --- | --- | --- |
| `ExtendedFloatingActionButton` | 56 / 16 | 24 / 12 | 16 / 20 | labelLarge |
| `SmallExtendedFloatingActionButton` | 56 / 16 | 24 / 8 | 16 / 16 | titleMedium |
| `MediumExtendedFloatingActionButton` | 80 / 20 | 28 / 12 | 26 / 26 | titleLarge |
| `LargeExtendedFloatingActionButton` | 96 / 28 | 36 / 16 | 28 / 28 | headlineSmall |

必填 `onClick`。采用 `text: Component` 和 `icon: Component` 的图文模式时，由宿主绑定 `expanded: bool`（默认 `true`）。收起时宽度以 FastSpatial 过渡到对应图标 FAB 的边长，文字隐藏，图标保留。仅文字时保持展开；自定义一行内容可改用默认 `content` 插槽，不要混用两种模式。基础款展开最小宽度 80 dp，纯文字两侧各 20 dp。

`shape`、`containerColor`、`contentColor`、`elevation`、`interactionSource` 和输入反馈同 [FloatingActionButton](FloatingActionButton.md)。默认 primaryContainer / onPrimaryContainer；静止 6 dp、悬停 8 dp。Tab、Space、Enter 与指针点击作用于整个按钮。收起仍保留文字对应的名称，复杂插槽应显式提供 `Accessible.name`。滚动时是否收起由宿主决定。

[默认值与形状](FloatingActionButtonDefaults.md) · [场景源码](../../tools/screenshots/ExtendedFloatingActionButton/Variants.qml)
