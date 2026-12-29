# Tooltip 工具提示

[组件总览](../components.md) · 官方 [Overview](https://m3.material.io/components/tooltips/overview) · [Guidelines](https://m3.material.io/components/tooltips/guidelines) · [Specs](https://m3.material.io/components/tooltips/specs) · [Accessibility](https://m3.material.io/components/tooltips/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

本组对应 Compose 的 `TooltipBox`、`PlainTooltip`、`RichTooltip`、`TooltipState`、`TooltipDefaults` 和 `TooltipAnchorPosition`。提示不应承载必须完成的操作或唯一的无障碍名称。

![PlainTooltip、RichTooltip 与 TooltipBox](../screenshots/Tooltip/Variants.png)

## TooltipBox

```qml
import QtQuick
import MD3E.Components as M

M.TooltipBox {
    width: 120; height: 56
    positioning: M.TooltipAnchorPosition.Below
    state: M.TooltipState { initialIsVisible: true; isPersistent: true }
    tooltip: Component {
        M.PlainTooltip {
            content: Component { Text { text: qsTr("More options") } }
        }
    }
    M.Button {
        anchors.fill: parent
        onClick: () => {}
        Text { text: qsTr("Anchor") }
    }
}
```

`TooltipBox` 的默认插槽是锚点，`tooltip` 是必填 Component。`state` 默认创建 `TooltipState`；`focusable`、`enableUserInput`、`hasAction` 对应 Compose 的交互开关。非持久提示由锚点悬停或键盘视觉焦点触发，持久提示由调用方调用 `state.show()`/`state.dismiss()` 管理。

## PlainTooltip 与 RichTooltip

```qml
import QtQuick
import MD3E.Components as M

Column {
    spacing: 16
    M.PlainTooltip {
        caretEnabled: true
        content: Component { Text { text: qsTr("Copy") } }
    }

    M.RichTooltip {
        title: Text { text: qsTr("Keyboard shortcut") }
        text: Text { text: qsTr("Press Ctrl+C to copy.") }
        action: M.TextButton {
            onClick: () => {}
            Text { text: qsTr("Got it") }
        }
    }
}
```

`PlainTooltip` 可用 `content` Component 或默认子项提供内容，`maxWidth` 默认 200dp，最小尺寸 40×24dp，容器圆角 4dp，默认 `inverseSurface`/`inverseOnSurface`。`RichTooltip` 通过 `title`、`text` 和 `action` 插槽提供内容，`colors` 类型为 `RichTooltipColors`，默认最大宽度 320dp，圆角 12dp，容器 `surfaceContainer`，正文 `onSurfaceVariant`，操作 `primary`。两者都支持 `caretEnabled` 和 `caretSize`（默认 16×8dp），箭头方向由 `TooltipBox` 绑定。

`TooltipAnchorPosition` 支持 `Above`、`Below`、`Left`、`Right`、`Start` 和 `End`。Start/End 在 RTL 中镜像。`TooltipDefaults` 提供尺寸、颜色、锚点间距和 `richTooltipColors()`；`TooltipState` 的 `initialIsVisible`、`isPersistent`、`isVisible` 为公开状态。

## 状态、动画和无障碍

默认锚点间距为 4dp，窗口边缘保留 `TooltipDefaults` 的 edge padding；无法放置在首选方向时自动翻转并限制在窗口内。提示本身不抢焦点；当 `focusable` 或 `hasAction` 为真时，操作内容可进入 Tab 链。默认显示/关闭延时来自 `Appearance.tooltip`，持久状态不会自动 dismiss。TooltipBox 关闭策略包含 Esc 和点击锚点外部。

Plain 使用 `Typography.bodySmall`，Rich 标题使用 `titleSmall`、正文使用 `bodyMedium`，长文本会在最大宽度内换行而非强制单行省略。提示设置 `Accessible.ToolTip`；应用应让锚点仍有自己的名称。真实读屏器播报和平台触摸手势尚未验证。

源码：[TooltipBox](../../src/components/TooltipBox/TooltipBox.qml) · [PlainTooltip](../../src/components/PlainTooltip/PlainTooltip.qml) · [RichTooltip](../../src/components/RichTooltip/RichTooltip.qml) · [TooltipDefaults](../../src/components/TooltipDefaults/TooltipDefaults.qml) · [TooltipState](../../src/components/TooltipState/TooltipState.qml)
