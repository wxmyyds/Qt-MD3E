# ButtonElevation

[Button 用法与交互](Button.md) · [M3 规格](https://m3.material.io/components/buttons/specs) · [C++ 源码](../../src/components/ButtonElevation/ButtonElevation.cpp) · [示例场景](../../tools/screenshots/Button/Variants.qml)

独立按钮随交互插值标高，禁用优先于按下、聚焦和悬停。禁用默认无阴影，按钮组内不会单独投影。

![Button · ButtonElevation 的使用场景](../screenshots/Button/Variants.png)

**属性** · `real`：`defaultElevation`、`pressedElevation`、`focusedElevation`、`hoveredElevation`、`disabledElevation`

**方法** · `copy(overrides)`
