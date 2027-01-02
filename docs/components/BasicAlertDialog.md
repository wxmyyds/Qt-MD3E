# BasicAlertDialog

[Dialog 用法与交互](Dialog.md) · [M3 规格](https://m3.material.io/components/dialogs/specs) · [C++ 源码](../../src/components/BasicAlertDialog/BasicAlertDialog.cpp) · [示例场景](../../tools/screenshots/Dialog/BasicAlertDialog.qml)

为自定义内容提供模态层、焦点和退出策略。默认内容应提供自身尺寸和外观，容器宽度按 280–560 dp 约束。

![Dialog · BasicAlertDialog 的使用场景](../screenshots/Dialog/BasicAlertDialog.png)

**默认插槽** · `content`

**属性**

- `bool`：`visibleInOverlay`
- `var`：`onDismissRequest`
- `QtObject`：`properties`

**只读** · `bool`：`opened`

绑定 `visibleInOverlay` 时，按钮和 `onDismissRequest` 回调只更新宿主状态。详见[显示绑定与关闭策略](Dialog.md#显示绑定与关闭策略)。

**方法** · `open()`、`close()`
