# IconToggleButton 图标切换按钮

[组件总览](../components.md) · [概览](https://m3.material.io/components/icon-buttons/overview) · [指南](https://m3.material.io/components/icon-buttons/guidelines) · [规格与令牌](https://m3.material.io/components/icon-buttons/specs) · [无障碍](https://m3.material.io/components/icon-buttons/accessibility) · [Compose Material 3 1.5.0](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [AndroidX 源码](https://github.com/androidx/androidx/blob/81a15b38f0c7/compose/material3/material3/src/commonMain/kotlin/androidx/compose/material3/IconButton.kt)

以图标表示可持续的选择，如收藏、静音。使用必填 `checked: bool` 和 `onCheckedChange: var`；激活请求相反的值，不修改外部绑定。

![第二行未选中，第三行选中](../screenshots/IconButton/Variants.png)

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.OutlinedIconToggleButton {
    id: favorite
    Accessible.name: qsTr("Favorite")
    checked: false
    onCheckedChange: next => checked = next
    shapes: M.IconButtonDefaults.toggleableShapes()
    MaterialSymbol { text: "favorite"; fill: favorite.checked ? 1 : 0 }
}
```

`IconToggleButton` 选中用 primary 图标；`FilledIconToggleButton` 从 surfaceContainer / onSurfaceVariant 切换到 primary / onPrimary；`FilledTonalIconToggleButton` 从 secondaryContainer / onSecondaryContainer 切换到 secondary / onSecondary；`OutlinedIconToggleButton` 选中用 inverseSurface / inverseOnSurface 并取消描边。工具栏可为默认图标提供上下文颜色。

默认 `shape` 为固定全圆角；可用 [IconButtonDefaults](IconButtonDefaults.md) 的 `toggleableShapesFor(height, square)` 设置 [IconToggleButtonShapes](IconToggleButtonShapes.md)。按下形状优先，释放回到 `checkedShape` 或 `shape`。`colors` 使用 [IconToggleButtonColors](IconToggleButtonColors.md)，`border` 可为空。

[C++ 声明](../../src/components/IconToggleButton/IconToggleButton.h) · [实现](../../src/components/IconToggleButton/IconToggleButtonBase.cpp) · [容器与配色](../../src/components/IconButton/IconButtonContent.cpp)

默认 `content`、`containerSize` 的五档尺寸和三档宽度、`interactionSource`、涟漪、键盘焦点和禁用行为见 [IconButton](IconButton.md)。Tab 后用 Space 或 Enter 切换；可勾选角色报告 `checked`。请提供不随状态变化的 `Accessible.name`。
