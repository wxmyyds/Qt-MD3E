# Snackbar 消息条

[组件总览](../components.md) · 官方 [Overview](https://m3.material.io/components/snackbar/overview) · [Guidelines](https://m3.material.io/components/snackbar/guidelines) · [Specs](https://m3.material.io/components/snackbar/specs) · [Accessibility](https://m3.material.io/components/snackbar/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

Snackbar 用于告知已发生的非阻断结果；需要用户明确作出选择时使用 [Dialog](Dialog.md)。需要排队、计时和返回结果时使用 [SnackbarHost](SnackbarHost.md) 与 [SnackbarHostState](SnackbarHostState.md)。

![独立消息条与 SnackbarHost](../screenshots/Snackbar/Variants.png)

## 独立 Snackbar

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

M.Snackbar {
    width: 520
    content: Text { text: qsTr("Saved to drafts") }
    action: M.TextButton {
        onClick: () => {}
        Text { text: qsTr("Undo") }
    }
    dismissAction: M.IconButton {
        Accessible.name: qsTr("Dismiss")
        onClick: () => {}
        MaterialSymbol { text: "close" }
    }
}
```

`content`、`action` 和 `dismissAction` 是可选 Component 插槽。独立实例不自带计时器或自动消失策略，显示、关闭和业务回调由宿主控制。`actionOnNewLine` 为 `true` 时操作单独占一行；默认只在调用方明确选择时换行。

| 属性 | 默认值 |
| --- | --- |
| `shape` | `SnackbarDefaults.shape`，4dp。 |
| `containerColor`、`contentColor` | `inverseSurface` / `inverseOnSurface`。 |
| `actionColor`、`actionContentColor` | `inversePrimary`；数据模式分别用于默认操作和插槽操作。 |
| `dismissActionContentColor` | `inverseOnSurface`。 |
| `snackbarData` | 默认 null；设置后由数据对象生成消息、操作和关闭按钮，并忽略三个插槽。 |

单行最小高 48dp，多行约 68dp，最大宽 600dp。正文使用 BodyMedium，操作使用 LabelLarge，关闭图标 24dp，表面使用 Level 3 阴影。`Snackbar` 的数据模式内置 `TooltipBox` + `PlainTooltip` 的 Dismiss 提示；自定义 dismissAction 时应保留清晰的无障碍名称。

## Host 与队列

```qml
import QtQuick
import MD3E.Components as M

Item {
    width: 440; height: 120
    M.SnackbarHostState { id: messages }
    M.SnackbarHost {
        width: parent.width
        height: 120
        hostState: messages
    }

    Component.onCompleted: messages.showSnackbar(
        qsTr("Message sent"), qsTr("View"), true,
        M.SnackbarDuration.Indefinite
    )
}
```

`SnackbarHostState.showSnackbar()` 返回 Promise，完成值是 `SnackbarResult.Dismissed` 或 `SnackbarResult.ActionPerformed`。消息按调用顺序排队；当前消息完成后才呈现下一条。`SnackbarHost` 默认使用 `Snackbar` 作为委托，也可以设置 `snackbar: Component { Snackbar { ... } }`，自定义委托必须能接收 `snackbarData` 并提供高度。

Host 在底部居中显示消息，保留主题 margin，退出时停止接受输入并恢复离开前的焦点。入场/退出使用 0.8–1 的缩放和淡入淡出；Qt 实现按 Compose 的 Host 语义管理队列，但没有 Kotlin 协程取消机制。

## 数据类型

- `SnackbarVisuals`：必填 `message`，可选 `actionLabel`，`withDismissAction` 默认 false，`duration` 默认无操作 Short、有操作 Indefinite。
- `SnackbarData`：必填 `visuals`；`performAction()` 返回 ActionPerformed，`dismiss()` 返回 Dismissed；重复完成不会影响队列。
- `SnackbarDuration`：`Short` 4 秒、`Long` 10 秒、`Indefinite` 不自动消失。
- `SnackbarResult`：Promise 的 `Dismissed` 或 `ActionPerformed` 枚举。
- `SnackbarDefaults`：提供 shape、颜色和操作内容色，数值来自 `Appearance.snackbar`。

默认 Host 会用 `Accessible.announce` 礼貌播报消息；具体播报取决于 Qt 平台和辅助技术。应用仍应避免将关键错误只放在 Snackbar 中。

源码：[Snackbar](../../src/components/Snackbar/Snackbar.qml) · [SnackbarHost](../../src/components/SnackbarHost/SnackbarHost.qml) · [SnackbarHostState](../../src/components/SnackbarHostState/SnackbarHostState.qml)
