# ButtonGroupMenuState

[ButtonGroup 用法与交互](ButtonGroup.md) · [M3 规格](https://m3.material.io/components/button-groups/specs) · [QML 源码](../../src/components/ButtonGroupMenuState/ButtonGroupMenuState.qml) · [示例场景](../../tools/screenshots/ButtonGroup/Layouts.qml)

观察 `isExpanded` 判断溢出菜单是否打开。初始为关闭，`show()` 请求打开，`dismiss()` 收起；没有溢出项时不展示菜单。

![ButtonGroup · ButtonGroupMenuState 的使用场景](../screenshots/ButtonGroup/Layouts.png)

**属性** · `bool`：`initialIsExpanded`、`isExpanded`

**方法** · `show()`、`dismiss()`
