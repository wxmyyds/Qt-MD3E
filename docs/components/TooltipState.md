# TooltipState

[Tooltip 用法与交互](Tooltip.md) · [M3 规格](https://m3.material.io/components/tooltips/specs) · [C++ 源码](../../src/components/TooltipState/TooltipState.cpp) · [示例场景](../../tools/screenshots/Tooltip/Variants.qml)

初始隐藏，`show()` 打开、`dismiss()` 关闭。`isPersistent` 用于需要用户主动关闭的提示；宿主可读取 `isVisible`。

![Tooltip · TooltipState 的使用场景](../screenshots/Tooltip/Variants.png)

**属性** · `bool`：`initialIsVisible`、`isPersistent`、`isVisible`

**方法** · `show()`、`dismiss()`
