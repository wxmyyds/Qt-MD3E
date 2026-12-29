# Dialog 对话框

[组件总览](../components.md) · 官方 [Overview](https://m3.material.io/components/dialogs/overview) · [Guidelines](https://m3.material.io/components/dialogs/guidelines) · [Specs](https://m3.material.io/components/dialogs/specs) · [Accessibility](https://m3.material.io/components/dialogs/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

本库严格对应 Compose Material 3 的 `AlertDialog`、`BasicAlertDialog` 和 `AlertDialogDefaults`。M3 没有独立公开的 `FullScreenDialog`；全屏编辑页应由应用用 TopAppBar、正文和基础弹层组合，而不是在 AlertDialog 上增加 `variant` 字符串。

![AlertDialog](../screenshots/Dialog/AlertDialog.png)

## AlertDialog

```qml
import QtQuick
import MD3E.Components as M
import MD3E.Icons

Item {
    id: page
    width: 480; height: 360
    property bool confirming: false

    M.Button {
        anchors.centerIn: parent
        onClick: () => page.confirming = true
        Text { text: qsTr("Delete item") }
    }
    M.AlertDialog {
        visibleInOverlay: page.confirming
        onDismissRequest: () => page.confirming = false
        icon: MaterialSymbol { text: "delete" }
        title: Text { text: qsTr("Delete this item?") }
        text: Text { text: qsTr("This action cannot be undone.") }
        confirmButton: M.TextButton {
            onClick: () => page.confirming = false
            Text { text: qsTr("Delete") }
        }
        dismissButton: M.TextButton {
            onClick: () => page.confirming = false
            Text { text: qsTr("Cancel") }
        }
    }
}
```

`confirmButton` 是必填插槽；`dismissButton`、`icon`、`title` 和 `text` 是可选的 `Component` 插槽，可放入库控件或自定义 QML 内容。插槽中的 `Text`、`MaterialSymbol` 会被组件按照相应的颜色和排版令牌处理。按钮事件由调用方绑定，组件不会替用户自动改变业务状态。

属性：

- `visibleInOverlay` 控制弹层可见性，`opened` 只读；也可用 `open()` 和 `close()` 命令式控制。
- `onDismissRequest` 是可赋值的回调变量，因 Esc 或点击外部关闭时调用一次。确认和取消按钮的行为由调用方定义。
- `shape` 默认 28dp，`containerColor` 默认 `surfaceContainerHigh`，`iconContentColor` 默认 `secondary`，`titleContentColor` 默认 `onSurface`，`textContentColor` 默认 `onSurfaceVariant`，`tonalElevation` 默认 0。
- `properties` 是 Qt 对 `DialogProperties` 的适配对象，支持 `dismissOnBackPress` 和 `dismissOnClickOutside`，两项默认均为 `true`。

## BasicAlertDialog

![BasicAlertDialog 自定义内容](../screenshots/Dialog/BasicAlertDialog.png)

`BasicAlertDialog` 只提供模态、遮罩、关闭策略和动画；正文是默认内容插槽，可以直接组合任意 Item：

```qml
import QtQuick
import MD3E.Components as M

M.BasicAlertDialog {
    id: dialog
    visibleInOverlay: true

    Rectangle {
        width: 360
        height: 196
        radius: 28
        Column {
            anchors.fill: parent
            anchors.margins: 24
            M.TextButton {
                onClick: () => dialog.close()
                Text { text: qsTr("Close") }
            }
        }
    }
}
```

`BasicAlertDialog` 默认不添加容器背景，调用方负责内容表面、尺寸、颜色和无障碍语义。它适合需要自定义布局但仍要遵守 Dialog 模态焦点和遮罩行为的场景。

## 显示绑定与关闭策略

五种对话框（AlertDialog、BasicAlertDialog、DatePickerDialog、TimePickerDialog、VibrantTimePickerDialog）共用同一套显示和关闭逻辑。绑定 `visibleInOverlay` 时，在按钮和 `onDismissRequest` 回调里更新宿主布尔值，如上例的 `page.confirming`。不要直接给已绑定的属性赋值，否则 QML 会移除绑定。

按 [Compose Material 3 1.5.0](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) 的 `AlertDialog.kt`、`DatePickerDialog.kt` 和 `TimePickerDialog.kt`，系统关闭请求与按钮点击分开处理。Qt 适配采用原生 [Dialog.rejected()](https://doc.qt.io/qt-6.8/qml-qtquick-controls-dialog.html#rejected-signal) 区分二者。关闭策略允许时，Esc 或点击外部由 Qt 关闭弹层，退出完成后调用一次 `onDismissRequest`；宿主置为 `false` 或调用 `close()` 不触发该回调。带退出动画时，`opened` 在退出开始时变为 `false`，`visibleInOverlay` 在退出完成时才变为 `false`。退出途中重新打开不会收到上一次未完成的关闭回调。

## 尺寸、动效与无障碍

`AlertDialog` 宽度限制为 280–560dp，默认使用 `Appearance.dialog.preferredWidth`，内边距 24dp；有图标时标题居中，否则起始对齐。操作区间距 8dp，空间不足时按 Flow 换行。容器遮罩使用主题 `scrim`，弹层入场从 90% 缩放并淡入，退出淡出；阴影使用主题 Level 3 的绘制实现，`tonalElevation` 仍可单独覆盖。

打开后焦点应留在弹层内，Tab/Shift+Tab 在内容和操作间移动，Esc 遵循 `properties`。标题、正文、图标和自定义控件应提供清晰的 `Accessible.name`；组件设置 Dialog 角色，但未在真实屏幕阅读器上验证播报。Qt 使用 `visibleInOverlay` 而不是 `open` 或 `state`，避免与 Qt Quick Item 的原生状态机属性冲突。

源码：[AlertDialog](../../src/components/AlertDialog/AlertDialog.qml) · [BasicAlertDialog](../../src/components/BasicAlertDialog/BasicAlertDialog.qml) · [AlertDialogDefaults](../../src/components/AlertDialogDefaults/AlertDialogDefaults.qml)
