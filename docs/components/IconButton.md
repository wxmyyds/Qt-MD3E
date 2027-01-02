# IconButton 图标按钮

[组件总览](../components.md) · [概览](https://m3.material.io/components/icon-buttons/overview) · [指南](https://m3.material.io/components/icon-buttons/guidelines) · [规格与令牌](https://m3.material.io/components/icon-buttons/specs) · [无障碍](https://m3.material.io/components/icon-buttons/accessibility) · [Compose Material 3 1.5.0](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [AndroidX 源码](https://github.com/androidx/androidx/blob/81a15b38f0c7/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/IconButton.kt)

为有明确图形含义的操作提供紧凑入口。图标作为默认 `content` 传入；`Accessible.name` 说明动作，必要时用 [TooltipBox](Tooltip.md) 解释。图标本身不应重复播报。

![首行普通按钮，其余两行为未选中和已选中的图标切换按钮](../screenshots/IconButton/Variants.png)

| 普通类型 | 默认容器 / 内容 | 对应的[切换类型](IconToggleButton.md) |
| --- | --- | --- |
| `IconButton` | 透明 / 宿主内容色或 onSurfaceVariant | `IconToggleButton` |
| `FilledIconButton` | primary / onPrimary | `FilledIconToggleButton` |
| `FilledTonalIconButton` | secondaryContainer / onSecondaryContainer | `FilledTonalIconToggleButton` |
| `OutlinedIconButton` | 透明 / onSurfaceVariant，outlineVariant 描边 | `OutlinedIconToggleButton` |

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.FilledIconButton {
    Accessible.name: qsTr("Edit")
    onClick: () => console.log("Edit")
    containerSize: M.IconButtonDefaults.mediumContainerSize(M.IconButtonDefaults.Wide)
    shapes: M.IconButtonDefaults.shapesFor(containerSize.height)
    MaterialSymbol { text: "edit" }
}
```

## 尺寸与交互

![窄、等宽、宽三列，XS 至 XL 五行](../screenshots/IconButton/Sizes.png)

| `IconButtonDefaults` 工厂 | 高度 | Narrow / Uniform / Wide 宽度 | 图标 | 方圆角 / 按下圆角 |
| --- | ---: | --- | ---: | --- |
| `extraSmallContainerSize` | 32 | 28 / 32 / 40 | 20 | 12 / 8 |
| `smallContainerSize` | 40 | 32 / 40 / 52 | 24 | 12 / 8 |
| `mediumContainerSize` | 56 | 48 / 56 / 72 | 24 | 16 / 12 |
| `largeContainerSize` | 96 | 64 / 96 / 128 | 32 | 28 / 16 |
| `extraLargeContainerSize` | 136 | 104 / 136 / 184 | 40 | 28 / 16 |

必填 `onClick` 无参函数；`enabled` 默认开启。`containerSize: size` 是 Qt 对容器尺寸约束的映射，默认 40 × 40，独立热区至少 48 × 48。`shape` 默认全圆角；`shapes: IconButtonShapes` 为空时固定形状，传 `shapesFor(height, square)` 后按下形变，释放复原。`colors: IconButtonColors` 和可空 `border` 决定颜色与描边，图标按钮无独立阴影。禁用时内容降为 38% 不透明度，不触发动作。

Tab 聚焦，Space / Enter 或点击激活。悬停、键盘焦点、按压分别有状态层、焦点环和涟漪。可选 `interactionSource` 接收 `hovered`、`focused`、`pressed`。图标使用 [MaterialSymbol](../../src/icons/MaterialSymbol.h) 时会应用默认尺寸与配色。`MD3E.Icons` 的 `MaterialSymbol` 默认使用 Material Symbols Rounded，不随正文字体 `Fonts.ui` 改变。自定义图形需自行布局和设色。

[C++ 声明](../../src/components/IconButton/IconButton.h) · [实现](../../src/components/IconButton/IconButtonBase.cpp) · [容器与配色](../../src/components/IconButton/IconButtonContent.cpp) · [IconButtonDefaults](IconButtonDefaults.md) · [IconButtonColors](IconButtonColors.md) · [IconButtonShapes](IconButtonShapes.md)
