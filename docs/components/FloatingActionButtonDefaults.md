# FloatingActionButtonDefaults

[FloatingActionButton 用法与交互](FloatingActionButton.md) · [M3 规格](https://m3.material.io/components/floating-action-button/specs) · [C++ 接口](../../src/components/FloatingActionButtonDefaults/FloatingActionButtonDefaults.h) · [实现](../../src/components/FloatingActionButtonDefaults/FloatingActionButtonDefaults.cpp) · [示例场景](../../tools/screenshots/FloatingActionButton/Variants.qml)

容器色默认为 primaryContainer。`contentColorFor` 解析对应前景；`elevation()`、`loweredElevation()` 和 `bottomAppBarFabElevation()` 分别用于普通、降低和栏内场景。

![FloatingActionButton · FloatingActionButtonDefaults 的使用场景](../screenshots/FloatingActionButton/Variants.png)

**只读**

- `real`：`shape`、`smallShape`、`mediumShape`、`largeShape`、`extendedFabShape`、`smallExtendedFabShape`、`mediumExtendedFabShape`、`largeExtendedFabShape`、`mediumIconSize`、`largeIconSize`
- `color`：`containerColor`

**工厂与方法** · `contentColorFor(background)`、`elevation(overrides)`、`loweredElevation(overrides)`、`bottomAppBarFabElevation(overrides)`
