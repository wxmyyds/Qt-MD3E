# ListItem 列表项

[组件总览](../components.md) · [列表](List.md) · [源码](../../src/components/ListItem/ListItem.qml) · [主题令牌](../../src/theme/Appearance.qml)

官方依据（M3 Expressive）：[概览](https://m3.material.io/components/lists/overview) · [使用指南](https://m3.material.io/components/lists/guidelines) · [规格与令牌](https://m3.material.io/components/lists/specs) · [无障碍](https://m3.material.io/components/lists/accessibility)

`M.ListItem` 是 `M.List` 的根委托，不是独立按钮。整行主操作、选择和尾部操作均由列表分发。

```qml
import QtQuick
import MD3E.Components as M

M.List {
    width: 360; height: 180
    model: 3
    selectionMode: "multiAction"
    delegate: M.ListItem {
        text: "笔记 " + (index + 1)
        supportingText: "今天更新"
        avatarText: "林"
        actions: [{text: "收藏", iconName: "bookmark"}, {text: "分享", iconName: "share"}]
    }
    onActionTriggered: (i, n) => console.log(i, n)
}
```

## 内容与组合

| 接口 | 说明 |
| --- | --- |
| `index`、`text` | 必填。列表提供索引，应用提供非空标签，使用自定义正文时仍要提供可读的标签。 |
| `overline`、`supportingText`、`trailingText` | 上方短标签、辅助说明和尾部补充文字。主标签最多两行，说明最多三行，过长省略。 |
| `iconName`、`avatarText`、`leading` | 三选一，前置图标、圆形文字头像或自定义前置内容。头像默认 `primaryContainer/onPrimaryContainer`。 |
| `content`、`trailing` | 自定义正文和尾部内容。与 `leading` 一样为 Component，根项应有自然尺寸。正文获得可用宽度，替换内置文字排版。 |
| `trailingIconName`、`actions` | 静态尾部图标或独立操作数组，后者每项必须提供非空 `text` 和 `iconName`。静态图标、自定义尾部、独立操作、选择指示和展开箭头互斥。 |
| `expandedContent` | 仅单操作模式，用 Component 提供按需加载的展开区，按列表宽度和内容高度布局。收起结束后卸载。 |
| `enabled`、`dragged` | 可禁用单行。`dragged` 由外部提供，仅表现拖动态并暂停操作。 |
| `valid`、`selected`、`expanded`、`pressed`、`hovered`、`visualFocus` | 只读状态。无效组合不显示，不响应操作。 |

## 视觉、输入与无障碍

- `Appearance.list` 集中管理样式。左右内边距 16，上下 10，槽间距 12，图标 20，头像 40。按一、二、三行内容分别以 56、72、88 dp 为最小高度（`oneLineHeight`、`twoLineHeight`、`threeLineHeight`），不限制内容撑高。上方标签与说明同时出现或说明换行时按三行计算。默认达到 80 dp 后靠上对齐，尾部操作的点击区域填满主行高度。主标签 `bodyLarge`、说明 `bodyMedium`、短标签及尾部文字 `labelSmall`。默认 `onSurface` 和 `onSurfaceVariant`。
- 标准行默认方角；分段组外角 16、内角 4，悬停内角 12。按下、主区键盘聚焦、选中、展开或拖动时圆角为 16。选中使用 `secondaryContainer/onSecondaryContainer` 并显示勾选或复选框；禁用文字采用 38% 的 `onSurface`。可覆盖 `containerColor`、`contentColor`、`supportingColor`、`stateLayerColor`、`focusIndicatorColor` 和 `shadowColor`。
- 普通和悬停无投影。依据拖动状态图与重排令牌，拖动时使用 `tertiaryContainer/onTertiaryContainer` 和投影。复用状态层、涟漪和独立图标按钮，主区键盘焦点环为 3 的 `secondary` 内描边。圆角、展开高度和箭头使用主题快速空间动效，容器颜色使用快速效果动效。
- 主区无障碍名称组合上方标签、主标签、说明及尾部文字。单选和多选整行分别使用单选按钮和复选框角色、选中状态；只读为列表项，操作为按钮。Qt 6.8 通过无障碍描述表示展开或收起。尾部按钮有独立名称。键盘操作见[列表](List.md)，未用真实读屏软件验证播报。
- 三个展示插槽用于非交互内容，图片和视频缩略图可通过前置插槽提供。请为正文保留最大宽度，窄视口应减少尾部操作或缩短元信息，不要在选择行嵌套操作。自定义内容的可读性、无障碍和触控尺寸由调用方负责。RTL 使用 `LayoutMirroring.enabled` 与 `LayoutMirroring.childrenInherit`。

Gallery 示例：[ListExample.qml](../../tools/gallery/ListExample.qml)。
