# Card 卡片

[组件总览](../components.md) · [源码](../../src/components/Card/Card.qml) · [截图](../screenshots/Card/Variants.png)

官方依据：[Cards Overview](https://m3.material.io/components/cards/overview) · [Guidelines](https://m3.material.io/components/cards/guidelines) · [Specs](https://m3.material.io/components/cards/specs) · [Accessibility](https://m3.material.io/components/cards/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

`Card` 是默认的填充卡片。它只负责容器、形状、状态层与可选的整卡操作；内边距、排版、媒体和局部操作由 `content` 插槽决定。

![Card、ElevatedCard 与 OutlinedCard 浅深色效果](../screenshots/Card/Variants.png)

## 用法

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Theme

M.Card {
    width: 320
    onClick: () => console.log("open card")
    Item {
        implicitWidth: 288
        implicitHeight: 96
        Column {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 8
            Text { text: "湖畔徒步"; color: Theme.colors.onSurface; font.family: Typography.titleLarge.family; font.pixelSize: Typography.titleLarge.pixelSize }
            Text { text: "周六上午 9:00 出发"; color: Theme.colors.onSurfaceVariant }
        }
    }
}
```

## 类型与接口

| 类型 | 用途 | 默认值 |
| --- | --- | --- |
| `Card` | 填充卡 | `CardDefaults.cardColors()`、`cardElevation()` |
| `ElevatedCard` | 抬升卡 | `elevatedCardColors()`、`elevatedCardElevation()` |
| `OutlinedCard` | 描边卡 | `outlinedCardColors()`、`outlinedCardElevation()`、`outlinedCardBorder()` |

三个类型均提供 `content`、`onClick`、`enabled`、`shape`、`colors`、`elevation` 和 `interactionSource`。`Card` 与 `OutlinedCard` 还提供 `border`；`ElevatedCard` 不公开描边参数。`onClick` 为函数时启用整卡交互，为 `null` 时为纯容器。Qt 用 `Component` 插槽表达 Compose 的 `ColumnScope` 内容，用 QML 的 `shape` 对象或半径表达 `Shape`。

- `Card` 默认 `surfaceContainerHighest`、`onSurface`、静止标高 0。
- `ElevatedCard` 默认 `surfaceContainerLow`、静止标高 1，悬停标高 3。
- `OutlinedCard` 默认 `surface`、`outlineVariant` 1 dp 描边，静止标高 0。
- 默认形状为 12 dp；整卡可交互时最小布局目标为 48 × 48 dp。组件不自动增加内边距。
- `CardColors` 的禁用底色和内容色由工厂合成，不把整个自定义内容树强制降为半透明。`CardElevation` 只在提供交互源或 `onClick` 时解析交互状态。

## 交互与无障碍

整卡操作以按钮角色参与 Tab、鼠标、触摸、Space 和 Enter；`Accessible.name` 可显式提供名称，未提供时从内容中的 `Text` 推断。纯容器不占焦点，不拦截内部操作。悬停、聚焦、按下和拖动分别使用 M3 状态层，涟漪替代按下状态层；禁用后不响应输入。请不要在整卡点击表面内再放置独立操作。

[CardDefaults](CardDefaults.md) 管理工厂和默认形状，[CardColors](CardColors.md) 管理颜色，[CardElevation](CardElevation.md) 管理状态标高。`ElevatedCard` 与 [OutlinedCard](OutlinedCard.md) 是独立公开类型。

可点击卡片的键盘焦点环使用 `secondary`，默认宽 3 dp，距边缘 2 dp。独立卡片默认外绘。若外层会裁剪卡片（如[轮播](Carousel.md)的项目），在卡片自身设置 `clip: true` 即可将焦点环完整绘制在边界内，不改变卡片尺寸、圆角或点击区域。

## Qt 适配与限制

卡片按四个角分别绘制。为使 [Qt 6.8 软件渲染器](https://github.com/qt/qtdeclarative/blob/v6.8.3/src/quick/scenegraph/adaptations/software/qsgsoftwareinternalrectanglenode.cpp#L313)正确重绘圆角外的背景，表面将最大角半径同步到 `radius` 作遮挡判定，不改变各角形状。

[Compose Material 3 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar)中，`Card.kt` 委托 `Surface.kt` 处理交互；`Ripple.kt` 默认使用透明度反馈，另有可选的双线内环。Qt 适配保留状态层和单线焦点环，按卡片自身的 [Qt Quick `clip`](https://doc.qt.io/qt-6.8/qml-qtquick-item.html#clip-prop) 决定内绘或外绘，不自动推断祖先裁剪。开启裁剪也会裁去卡片边界外的投影，需保留完整投影时应在外围预留空间。

Compose 的 `Modifier`、`ColumnScope` 和 `BorderStroke` 在 QML 中分别映射为尺寸/布局属性、`Component content` 和 `{ width, color }` 的 `border` 对象。项目不复制 Qt Quick Controls 的文本属性，也不因缺少无障碍名称隐藏卡片。截图场景同时展示三种公开变体；真实 GPU 阴影、读屏播报尚未在本地离屏环境验证。
