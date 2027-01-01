# FloatingActionButtonElevation

[FloatingActionButton 用法与交互](FloatingActionButton.md) · [M3 规格](https://m3.material.io/components/floating-action-button/specs) · [C++ 源码](../../src/components/FloatingActionButtonElevation/FloatingActionButtonElevation.cpp) · [示例场景](../../tools/screenshots/FloatingActionButton/Variants.qml)

FAB 的静止、按下、聚焦和悬停标高。独立款默认 6 / 6 / 6 / 8 dp。使用 `copy` 可在保留其余状态的前提下修改悬停标高。

![FloatingActionButton · FloatingActionButtonElevation 的使用场景](../screenshots/FloatingActionButton/Variants.png)

**属性** · `real`：`defaultElevation`、`pressedElevation`、`focusedElevation`、`hoveredElevation`

**方法** · `copy(overrides)`
