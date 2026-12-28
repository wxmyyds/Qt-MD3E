# Badge 徽标

[组件总览](../components.md) · 官方 [Overview](https://m3.material.io/components/badges/overview) · [Guidelines](https://m3.material.io/components/badges/guidelines) · [Specs](https://m3.material.io/components/badges/specs) · [Accessibility](https://m3.material.io/components/badges/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

徽标只表达通知数量或简短状态，不接收点击，也不参与焦点链。点击和已读逻辑应由锚点控件处理。

![圆点、数字、BadgedBox 与文本徽标](../screenshots/Badge/Variants.png)

## Badge

```qml
import QtQuick
import MD3E.Components as M

Row {
    spacing: 16
    M.Badge {}

    M.Badge {
        content: Component { Text { text: "12" } }
    }

    M.Badge {
        content: Component { Text { text: "NEW" } }
    }
}
```

不提供 `content` 时显示无内容圆点；提供 `content: Component` 或默认子项时显示带内容徽标。内容可以是 `Text`、图标或其它 Item，不强制限制为数字，也不对内容做 `999+` 截断。

| 属性 | 说明 |
| --- | --- |
| `containerColor` | 默认 `BadgeDefaults.containerColor`，对应主题 `error`。 |
| `contentColor` | 默认通过 `Appearance.contentColorFor(containerColor)` 推导；自定义容器色时可显式覆盖。 |
| `content` / `contentData` | 可选 Component 插槽与默认内容别名。 |
| `implicitWidth` / `implicitHeight` | 无内容使用 `BadgeDefaults.size`；有内容高度使用 `BadgeDefaults.largeSize`，宽度按内容和水平内边距计算。 |

## BadgedBox

`BadgedBox` 是 Compose `BadgedBox` 的 Qt 组合容器：`badge` 为必填 Component，默认插槽放锚点内容。

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.BadgedBox {
    width: 64; height: 64
    badge: Component {
        M.Badge { content: Component { Text { text: "3" } } }
    }
    M.IconButton {
        anchors.centerIn: parent
        onClick: () => {}
        Accessible.name: qsTr("Inbox")
        MaterialSymbol { text: "mail" }
    }
}
```

点徽标在锚点右上角重叠，带内容徽标使用更大的内缩量；RTL 时自动镜像。`badge` 组件本身不 reparent 锚点内容，因此不会破坏锚点在布局、裁剪或堆叠上下文中的层级。

## 默认值、状态与无障碍

`BadgeDefaults.size` 默认 6dp，`largeSize` 默认 16dp，内容徽标水平内边距来自 `Appearance.badge.horizontalPadding`，形状为全圆。`BadgeDefaults.containerColor` 跟随主题错误色。徽标设置 `Accessible.ignored`，宿主应通过 `Accessible.description` 朗读完整数量或“有新通知”，例如视觉显示“999+”时仍可朗读真实计数。

本项目不在徽标内部实现通知清除、点击、悬停或涟漪；显示/隐藏动画也由宿主决定。与官方 Compose 的差异是 QML 用 Component/default-property 插槽表达 `content`，而不是 Kotlin composable lambda。

源码：[Badge](../../src/components/Badge/Badge.qml) · [BadgedBox](../../src/components/BadgedBox/BadgedBox.qml) · [BadgeDefaults](../../src/components/BadgeDefaults/BadgeDefaults.qml)
