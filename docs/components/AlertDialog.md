# AlertDialog

[Dialog 用法与交互](Dialog.md) · [M3 规格](https://m3.material.io/components/dialogs/specs) · [QML 源码](../../src/components/AlertDialog/AlertDialog.qml) · [示例场景](../../tools/screenshots/Dialog/AlertDialog.qml)

模态确认对话框。`confirmButton` 是必填操作，标题、图标、正文与次要操作可省略。带图标时标题居中，操作栏不足时换行。确认动作自行关闭弹窗。

![Dialog · AlertDialog 的使用场景](../screenshots/Dialog/AlertDialog.png)

**必填** · `Component`：`confirmButton`

**属性**

- `bool`：`visibleInOverlay`
- `var`：`onDismissRequest`
- `Component`：`dismissButton`、`icon`、`title`、`text`
- `real`：`shape`、`tonalElevation`
- `color`：`containerColor`、`iconContentColor`、`titleContentColor`、`textContentColor`
- `QtObject`：`properties`

**只读** · `bool`：`opened`

绑定 `visibleInOverlay` 时，按钮和 `onDismissRequest` 回调只更新宿主状态。详见[显示绑定与关闭策略](Dialog.md#显示绑定与关闭策略)。

**方法** · `open()`、`close()`
