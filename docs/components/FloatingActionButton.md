# FloatingActionButton 悬浮操作按钮

[组件总览](../components.md) · [概览](https://m3.material.io/components/floating-action-button/overview) · [指南](https://m3.material.io/components/floating-action-button/guidelines) · [规格与令牌](https://m3.material.io/components/floating-action-button/specs) · [无障碍](https://m3.material.io/components/floating-action-button/accessibility) · [Compose Material 3 1.5.0](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [AndroidX 源码](https://github.com/androidx/androidx/blob/81a15b38f0c7/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/FloatingActionButton.kt)

突出页面主要操作。默认内容为图标；需要文字时用 [ExtendedFloatingActionButton](ExtendedFloatingActionButton.md)，有多个相关操作时用 [FloatingActionButtonMenu](FloatingActionButtonMenu.md)。

![三档 FAB，下排为三组容器色和三组强调色](../screenshots/FloatingActionButton/Variants.png)

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons
import MD3E.Theme

M.MediumFloatingActionButton {
    Accessible.name: qsTr("Create")
    containerColor: Theme.colors.tertiaryContainer
    onClick: () => console.log("Create")
    MaterialSymbol { text: "add" }
}
```

| 公开类型 | 边长 | 圆角 | 图标 |
| --- | ---: | ---: | ---: |
| `FloatingActionButton` | 56 | 16 | 24 |
| `MediumFloatingActionButton` | 80 | 20 | 28 |
| `LargeFloatingActionButton` | 96 | 28 | 36 |

## 接口与状态

必填 `onClick: var` 无参回调。`content` 是默认插槽，不绘制文字标签。`shape`、`containerColor`、`contentColor`、`elevation: FloatingActionButtonElevation` 来自 [FloatingActionButtonDefaults](FloatingActionButtonDefaults.md)。默认 primaryContainer / onPrimaryContainer；可以使用 primary、secondary、tertiary 及其 Container 角色。内容色通过 `contentColorFor(containerColor)` 推导，自定义颜色建议同时指定内容色。

`elevation()` 静止、聚焦和按下为 6 dp，悬停 8 dp。`loweredElevation()` 为 1 / 3 dp，`bottomAppBarFabElevation()` 用于贴合栏体的场景。阴影在外框外绘制，父容器应预留空间。悬停显示状态层，按下出现涟漪，键盘聚焦出现焦点环；可选 `interactionSource` 报告 `hovered`、`focused`、`pressed`。Tab 聚焦，Space 或 Enter 执行动作。用 `Accessible.name` 给出动词短语，补充提示需单独组合 [TooltipBox](Tooltip.md)。

[标高字段](FloatingActionButtonElevation.md) · [场景源码](../../tools/screenshots/FloatingActionButton/Variants.qml)
