# Divider 分隔线

[组件总览](../components.md) · [源码](../../src/components/Divider/Divider.qml) · [Gallery 示例](../../tools/gallery/DividerExample.qml)

官方依据：[概览](https://m3.material.io/components/divider/overview) · [使用指南](https://m3.material.io/components/divider/guidelines) · [规格与令牌](https://m3.material.io/components/divider/specs) · [无障碍](https://m3.material.io/components/divider/accessibility)

通栏分隔线区分不同区域，缩进分隔线区分同一组内的相关内容。如果留白和排版本身已能表达分组，就不必在每项之间加线。较宽的布局也可用垂直分隔线区分并排区域。

## 水平与垂直

横线由外层分配宽度，默认高度为线厚。下面用双端缩进区分相关选项，用通栏分隔线区分不同区域。间距由布局提供，不包含在线厚中。

```qml
import QtQuick
import QtQuick.Layouts
import MD3E.Components as M
import MD3E.Theme

ColumnLayout {
    width: 320
    spacing: Appearance.divider.margin
    Text { text: "活动提醒"; color: Theme.colors.onSurface }
    M.Divider {
        Layout.fillWidth: true
        startInset: Appearance.divider.inset
        endInset: Appearance.divider.inset
    }
    Text { text: "提醒铃声"; color: Theme.colors.onSurface }
    M.Divider { Layout.fillWidth: true }
    Text { text: "隐私设置"; color: Theme.colors.onSurface }
}
```

竖线由外层分配高度，默认宽度为线厚。起始端和末端分别是顶部和底部。

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Theme

M.Divider {
    orientation: Qt.Vertical
    height: 120
    startInset: Appearance.divider.inset
    endInset: Appearance.divider.inset
}
```

## 接口与视觉规格

| 属性 | 默认值与行为 |
| --- | --- |
| `orientation` | 默认 `Qt.Horizontal`，设为 `Qt.Vertical` 绘制竖线。其他值不绘制。 |
| `startInset`、`endInset` | 默认均为 0。沿线两端向内缩进，不改变外层占用尺寸。水平时响应自身或继承的 `LayoutMirroring.enabled`，垂直时不交换上下端。 |
| `thickness` | 默认 1 个逻辑像素，对应 `md.comp.divider.thickness` 的 1 dp。若显式分配更大的横截面，线条居中；空间不足时限制到可用尺寸。 |
| `color` | 默认 `Theme.colors.outlineVariant`，对应 `md.comp.divider.color`，随明暗主题和动态配色更新。可逐实例覆盖。 |

- **缩进取舍**：Guidelines 描述默认的缩进线为两端等距；Specs 分别列出单端缩进（Inset，16/0）和双端缩进（Middle-inset，16/16）。本库默认通栏（Full width，0/0），用两端数值表达这三种布局，不额外设置变体开关。
- **布局**：[Appearance.divider](../../src/theme/Appearance.qml) 提供 `color`、`thickness`、`inset`（16）、`margin`（上下各 8）和 `supportingTextGap`（与辅助文字间距 4）。留白由外层布局按上下文选用。线长不自动绑定父项，需指定宽度或高度、锚点或布局填充。负缩进按 0 处理；缩进总和达到可用长度或线厚非正时不绘制。
- **状态和无障碍**：纯装饰直线，无文字、圆角、投影、动效、状态层、涟漪、触控目标或禁用变色。不接收点击，不参与 Tab 导航；设置 `Accessible.ignored`。官方未要求装饰线的最小对比度。不要单靠分隔线传达必要语义，应由标题或内容结构表达分组。未用真实读屏软件验证播报。

## 集成与验收

Gallery 的“分隔线”页可切换方向、两端缩进、2 dp 线厚、主色覆盖和 RTL。下方列表展示通栏、双端缩进和辅助文字留白。线厚和主色开关用于演示覆盖能力，不是额外的官方变体。

[Menu](Menu.md) 复用双端缩进线，[DatePicker](DatePicker.md) 使用通栏线，[Dialog](Dialog.md) 按滚动位置显示上下边界线。对话框保留自身的颜色覆盖，三处均由原容器决定位置及可见性。
