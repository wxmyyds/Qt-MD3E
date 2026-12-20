# Card 卡片

[返回组件总览](../components.md) · [Card.qml](../../src/components/Card/Card.qml)

卡片把同一主题的内容和操作放在一个容器中。默认使用填充样式，卡片本身不响应点击。若整个内容只有一个操作，可以改用整卡点击。

官方依据（Material Design 3）：[概览](https://m3.material.io/components/cards/overview) · [使用指南](https://m3.material.io/components/cards/guidelines) · [规格与令牌](https://m3.material.io/components/cards/specs) · [无障碍](https://m3.material.io/components/cards/accessibility)

## 用法

```qml
import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme

M.Card {
    id: trip
    width: 320
    variant: "filled"
    clickable: true
    Accessible.name: "查看湖畔徒步行程"
    onClicked: console.log("打开行程")

    ColumnLayout {
        spacing: 8
        Text {
            text: "湖畔徒步"
            color: trip.contentColor
            font.pixelSize: Typography.titleLarge.pixelSize
        }
        Text {
            Layout.fillWidth: true
            text: "周六上午 9:00 从北门出发。"
            color: Theme.colors.onSurfaceVariant
            font.pixelSize: Typography.bodyMedium.pixelSize
            wrapMode: Text.Wrap
        }
    }
}
```

有多个操作时，保持 `clickable: false`，在内容布局内直接放入 [Button](Button.md)、[IconButton](IconButton.md) 或链接。不要在可点击的卡片里嵌套其他操作。

## 外观与状态

| 变体 | 默认底色 | 静止、聚焦、按下、禁用时的投影高度 | 悬停 | 拖动 |
| --- | --- | --- | --- | --- |
| `filled` | `surfaceContainerHighest` | 0 | 1 | 6 |
| `elevated` | `surfaceContainerLow` | 1 | 3 | 8 |
| `outlined` | `surface` | 0 | 1 | 6 |

- 表中数值使用 Qt 逻辑像素。投影采用 `shadow` 色。只有整卡可点击时才有悬停反馈。描边卡按官网状态图和令牌保留悬停时的轻微投影；按下或键盘聚焦时恢复静止高度。
- 圆角 12，默认四边内边距 16，可设为 0。卡片大小由内容的隐式尺寸和内边距决定。整卡可点击时，隐式尺寸和布局最小尺寸至少为 48 × 48；显式指定宽高时由调用方保证触控范围。成组展示时，官方规格建议卡间距不超过 8。
- 描边卡线宽 1，通常为 `outlineVariant`，键盘聚焦时为 `onSurface`。焦点环使用 `secondary`，宽 3，外距 2。父布局需为焦点环与投影留出空间。
- 悬停、键盘聚焦、按下和拖动分别使用 `onSurface` 的 8%、10%、10%、16%。按下使用 [RippleEffect](RippleEffect.md) 代替静态状态层，不重复叠色。涟漪淡入、扩散、淡出分别为 75、225、150 ms；[状态层](StateLayer.md) 悬停和拖动淡入 15 ms，聚焦淡入 45 ms，淡出 15 ms。正值投影变化复用 `expressiveFastEffects`。
- **禁用配色取舍**：填充卡按已确认的视觉方案，混合 38% 正常卡面色和 62% `surface`，而非直接叠加官网令牌的 38% `onSurface`。自定义 `containerColor` 也参与混合。另两种变体使用 `surface`，描边变为 12% `outline`。内容层透明度降至 38%，卡片和内部控件均不可操作。

## 公开接口

| 接口 | 说明 |
| --- | --- |
| `content` | 默认属性，接受一个可视根对象。用布局组合图文、媒体和操作，卡片负责放置和调整该根对象的大小。 |
| `variant` | `filled`（默认）、`elevated` 或 `outlined`。 |
| `clickable`、`clicked()` | 默认不可整卡点击。开启后需设置非空 `Accessible.name`，激活时发出信号。 |
| `enabled`、`dragged` | 默认启用、未拖动。宿主设置 `dragged` 显示拖动反馈并取消当前点击。 |
| `padding`、`radius`、`outlineWidth` | 覆盖内边距、圆角和描边宽度。实际圆角不超过短边的一半。 |
| `containerColor`、`contentColor`、`outlineColor` | 卡面、内容建议色和描边。`contentColor` 默认为 `onSurface`，由自定义内容显式绑定。 |
| `disabledContainerColor`、`disabledOutlineColor` | 直接覆盖禁用底色和描边。 |
| `stateLayerColor`、`rippleColor`、`focusIndicatorColor`、`shadowColor` | 分别覆盖状态层、涟漪、焦点环和阴影颜色。 |
| `valid`、`elevated`、`outlined`、`hovered`、`pressed`、`visualFocus`、`elevation` | 只读。未知变体或整卡操作缺少名称时 `valid` 为假，默认隐藏。 |

尺寸与状态默认值见 [Appearance.card](../../src/theme/Appearance.qml)。不强制排版模板；Gallery 示例使用 `titleLarge` 标题、`bodyMedium` 正文和 `onSurfaceVariant` 辅助文本。起始对齐、换行及媒体边缘裁剪由内容布局负责。

## 输入、无障碍与限制

- 整卡操作使用按钮角色。Tab 移入焦点后可用空格、回车或小键盘回车激活，也支持鼠标和触摸。内容不再单独接收输入。纯容器不占 Tab 停靠点，不触发整卡涟漪，内部操作独立参与焦点遍历。
- 为有意义的图文提供可读说明，装饰图片设置 `Accessible.ignored: true`。已验证键盘行为及按钮角色和名称，尚未使用真实读屏软件验收。
- 卡片不实现拖动排序、滑动删除、内部滚动或页面跳转。应用提供拖动等手势时，还需提供等效的单指和键盘操作。
- 在 [Gallery](../gallery.md) 的「Card 卡片」页切换变体、整卡操作、拖动状态、启用状态和 RTL，并用主题面板对比明暗配色。
