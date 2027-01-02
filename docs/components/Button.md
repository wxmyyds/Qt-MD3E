# Button 文字按钮

[组件总览](../components.md) · [概览](https://m3.material.io/components/buttons/overview) · [指南](https://m3.material.io/components/buttons/guidelines) · [规格与令牌](https://m3.material.io/components/buttons/specs) · [无障碍](https://m3.material.io/components/buttons/accessibility) · [Compose Material 3 1.5.0](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [AndroidX 源码](https://github.com/androidx/androidx/blob/81a15b38f0c7/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/Button.kt)

用来执行一次操作。需要保持选中状态时用 [ToggleButton](ToggleButton.md)；只有图标时用 [IconButton](IconButton.md)。

![填充、色调、抬升、描边、文字及禁用按钮](../screenshots/Button/Variants.png)

| 类型 | 容器 / 内容 | 静止 → 悬停标高（dp） |
| --- | --- | --- |
| `Button` | primary / onPrimary | 0 → 1 |
| `FilledTonalButton` | secondaryContainer / onSecondaryContainer | 0 → 1 |
| `ElevatedButton` | surfaceContainerLow / primary | 1 → 3 |
| `OutlinedButton` | 透明 / onSurfaceVariant，outlineVariant 描边 | 无 |
| `TextButton` | 透明 / primary | 无 |

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.Button {
    minContainerHeight: M.ButtonDefaults.mediumContainerHeight
    shapes: M.ButtonDefaults.shapesFor(minContainerHeight)
    onClick: () => console.log("Create")
    MaterialSymbol { text: "add" }
    Text { text: qsTr("Create") }
}
```

## 接口与布局

- 必填 `onClick: var` 是无参函数。`enabled` 默认 `true`。默认插槽 `content` 按行排列，先图标后短标签。按钮从直接子 `Text` 读取无障碍名称，复杂内容应设置 `Accessible.name`。
- `shape` 默认全圆角，`shapes: ButtonShapes` 默认 `null`。传入 `shapes` 选择 Expressive 形变重载，按下使用 `pressedShape`，松开恢复 `shape`，使用 DefaultEffects。`squareShapesFor(h)` 从方圆形开始。`minContainerHeight`、`minContainerWidth` 分别对应 Qt 中对可见容器的最小高度和宽度约束，默认 40、58；不是固定外框尺寸。
- `contentPadding` 为 `{start, top, end, bottom}`。固定形状默认水平 24、垂直 8，文字款水平 12；前置图标可用 `ButtonDefaults.buttonWithIconContentPadding` 或 `textButtonWithIconContentPadding`。形变重载按高度选取 `contentPaddingFor(h, hasStartIcon, hasEndIcon)`。图标、间隔、排版可查 `iconSizeFor(h)`、`iconSpacingFor(h)`、`textStyleFor(h)`。
- `colors: ButtonColors`、`elevation: ButtonElevation`、`border`（`{width, color}` 或 `null`）分别控制状态配色、标高与描边。`ButtonDefaults` 的 `buttonColors()`、`elevatedButtonColors()`、`filledTonalButtonColors()`、`outlinedButtonColors()`、`textButtonColors()` 接受字段覆盖。`outlinedButtonBorder(enabled, height)` 在禁用时用 10% 的 outlineVariant。

![五档高度的圆形与方圆形按钮](../screenshots/Button/Sizes.png)

| 档位 | 高度 | 水平 / 垂直内距 | 图标 / 间距 | 方圆角 / 按下圆角 | 排版 |
| --- | ---: | --- | --- | --- | --- |
| XS | 32 | 12 / 6 | 20 / 4 | 12 / 8 | labelLarge |
| S | 40 | 16 / 10 | 20 / 8 | 12 / 8 | labelLarge |
| M | 56 | 24 / 16 | 24 / 8 | 16 / 12 | titleMedium |
| L | 96 | 48 / 32 | 32 / 12 | 28 / 16 | headlineSmall |
| XL | 136 | 64 / 48 | 40 / 16 | 28 / 16 | headlineLarge |

## 输入和反馈

外层触控区至少 48 dp。Tab 聚焦，Space 或 Enter 激活；指针悬停显示状态层，按下显示涟漪，键盘焦点有独立焦点环。禁用时不分发点击，内容为 38% onSurfaceVariant。`interactionSource: QtObject` 为空时无需外部对象；需要观察时提供可写的布尔属性 `hovered`、`focused`、`pressed`。独立按钮按标高驱动阴影，[按钮组](ButtonGroup.md)中的按钮不单独投影。

[C++ 声明](../../src/components/Button/Button.h) · [实现](../../src/components/Button/ButtonBase.cpp) · [默认值与工厂](ButtonDefaults.md) · [配色](ButtonColors.md) · [形状](ButtonShapes.md) · [标高](ButtonElevation.md) · [场景源码](../../tools/screenshots/Button/Variants.qml)
