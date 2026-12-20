# Badge 徽标

[返回组件总览](../components.md) · [Badge.qml](../../src/components/Badge/Badge.qml)

在图标或导航项上标记新通知、数量或简短状态。徽标只显示信息，点击和已读逻辑由宿主处理。

官方依据（Material Design 3）：[概览](https://m3.material.io/components/badges/overview) · [使用指南](https://m3.material.io/components/badges/guidelines) · [规格与令牌](https://m3.material.io/components/badges/specs) · [无障碍](https://m3.material.io/components/badges/accessibility)

## 用法

```qml
import QtQuick
import MD3E.Components as M

M.IconButton {
    id: inbox
    property int unread: 1200
    text: "收件箱"
    iconName: "mail"
    variant: "standard"
    Accessible.description: unread > 0 ? unread + " 条未读" : ""
    onClicked: unread = 0

    Item {
        id: iconBounds
        z: 1
        anchors.centerIn: parent
        width: inbox.effectiveIconSize
        height: width
        M.Badge { target: iconBounds; value: inbox.unread }
    }
}
```

也可独立布局：`Badge { }` 显示圆点，`Badge { value: 12 }` 显示数字，`Badge { value: "NEW" }` 显示短文本。

## 公开接口

| 属性 | 约定 |
| --- | --- |
| `value: var` | 未设置或 `undefined` 是圆点。正整数显示计数，超过 999 显示 `999+`，数字 0 隐藏。字符串按原文显示，包括 `"0"`。 |
| `shown: bool` | 默认 `true`。宿主可设为 `false` 以隐藏徽标，保留内容。 |
| `target: Item` | 可选，指向图标边界。设置时绑定视觉父项和坐标；移除后恢复原布局。无目标时使用标准 Qt Quick 布局。 |
| `mirrored: bool` | 根据布局镜像、目标镜像或应用 RTL 方向自动计算，允许显式覆盖。只影响自动定位。 |
| `containerColor`、`contentColor` | 容器色与文本色，可按实例覆盖。 |
| `valid`、`active` | 只读。分别表示输入合法、内容应显示（`shown` 且有效且非数字 0）。`active` 不代表祖先可见或动画已结束。 |
| `displayText` | 只读，格式化后的文本；圆点、数字 0 或无效输入返回空字符串。`shown` 不改变此值。 |

短文本限 1–4 个 Unicode 码点，不接受全空白、多行或超长文本。负数、非整数、非有限数、`null` 和其他类型无效，不显示，也不转换为圆点。按纯文本绘制，不解释富文本；组合字符可能占多个码点。计数格式化和非法输入规则是本项目的接口约定。

## 尺寸与定位

以下为默认 Qt 逻辑像素。`Appearance.badge` 可统一覆盖尺寸、字体和配色。

| 变体 | 高 × 宽 | 圆角 | 图标末端顶角到徽标起始侧底角：向下 / 向内 |
| --- | --- | --- | --- |
| 小圆点 | 6 × 6 | 3 | 6 / 6 |
| 大徽标 | 16 × 16–34 | 8 | 14 / 12 |

- `dotSize` 为圆点直径，`height` 为大徽标高度及最小宽度，`maximumWidth` 为最大宽度，`horizontalPadding` 为单侧内边距 4。圆角随高度取一半。`typography` 默认 `Typography.labelSmall`；宽字符在限定区域内缩小字号，建议使用简短易读的状态词。
- `bottomFromTop` 和 `trailingInset` 控制大徽标的两个偏移量。LTR 向右扩展，RTL 向左扩展。`target` 应为实际图标边界而非按钮触控区；勿同时给徽标设置定位锚点。宿主需为越界部分留空间，避免祖先裁切、遮挡或与其他内容重叠。
- `containerColor` 和 `contentColor` 默认绑定 `Theme.colors.error`、`Theme.colors.onError`，跟随 浅色、深色主题 和主题覆盖。自定义颜色应保证至少 3:1 的对比度。

## 交互与无障碍

- 不接收点击、触摸，不获取键盘焦点，无独立悬停、按下、选中、禁用样式或涟漪。宿主处理点击、已读、禁用和显隐，导航项选中后可清除未读提示。
- 徽标本身不重复朗读、不单独触发提示。使用 [IconButton](IconButton.md) 作为宿主时，[Tooltip](Tooltip.md) 显示操作名称（例如“通知”）。宿主通过 `Accessible.description` 在名称后提供完整数量、短状态或“有新通知”，已读后清空。示例中视觉显示 `999+`，描述保留实际的 1200 条。
- 项目增加显隐动效：显示时使用 `Appearance.animation.expressiveFastSpatial` 缩放（350 ms），配合 `expressiveFastEffects` 淡入（150 ms）；隐藏时缩小并淡出（150 ms），保留退出前的文字和尺寸。快速反向切换从当前进度继续。计数变化不重复播放入场。

## Gallery 与限制

Gallery 的「Badge 徽标」页支持切换示例、点击通知图标标为已读、显示开关和 RTL 预览。

用 `shown` 或数字 0 控制显隐动效。直接隐藏祖先、覆盖 `visible` 或销毁组件不会等待退出动画。显隐动画不依赖可选的 `MD3E.Animation` 模块。
