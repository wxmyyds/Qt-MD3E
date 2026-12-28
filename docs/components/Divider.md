# Divider 分隔线

[组件总览](../components.md) · [HorizontalDivider](HorizontalDivider.md) · [VerticalDivider](VerticalDivider.md) · [DividerDefaults](DividerDefaults.md) · [截图](../screenshots/Divider/Orientations.png)

官方依据：[Divider Overview](https://m3.material.io/components/divider/overview) · [Guidelines](https://m3.material.io/components/divider/guidelines) · [Specs](https://m3.material.io/components/divider/specs) · [Accessibility](https://m3.material.io/components/divider/accessibility)

`HorizontalDivider` 分隔上下内容，`VerticalDivider` 分隔并排内容。

![HorizontalDivider 与 VerticalDivider](../screenshots/Divider/Orientations.png)

```qml
import QtQuick
import QtQuick.Layouts
import MD3E.Components as M

ColumnLayout {
    width: 320
    M.HorizontalDivider { Layout.fillWidth: true }
    RowLayout {
        Layout.fillWidth: true
        height: 80
        Text { text: "左" }
        M.VerticalDivider { Layout.fillHeight: true }
        Text { text: "右" }
    }
}
```

| 类型 | 默认尺寸行为 |
| --- | --- |
| `HorizontalDivider` | `implicitHeight = DividerDefaults.thickness`，默认 `Layout.fillWidth: true`。宽度由外层布局或锚点提供。 |
| `VerticalDivider` | `implicitWidth = DividerDefaults.thickness`，默认 `Layout.fillHeight: true`。高度由外层布局或锚点提供。 |

两者均有 `thickness`（默认 1 dp）和 `color`（默认 `outlineVariant`）。分隔线是装饰内容，忽略无障碍、不可点击、无状态层和无动效。缩进应由调用方通过外层布局的 `x`、边距或宽度表达。

[DividerDefaults](DividerDefaults.md) 是单例，提供 `thickness` 和 `color`。线的间距不是分隔线本身的尺寸，应由父布局负责。
