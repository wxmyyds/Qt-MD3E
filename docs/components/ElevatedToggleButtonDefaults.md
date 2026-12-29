# ElevatedToggleButtonDefaults

[ToggleButton 用法与交互](ToggleButton.md) · [M3 规格](https://m3.material.io/components/buttons/specs) · [QML 源码](../../src/components/ElevatedToggleButtonDefaults/ElevatedToggleButtonDefaults.qml) · [示例场景](../../tools/screenshots/Button/Toggle.qml)

抬升款的颜色和标高工厂。`elevation()` 取 1 dp 静止、3 dp 悬停，允许单独覆盖某一交互状态。

![ToggleButton · ElevatedToggleButtonDefaults 的使用场景](../screenshots/Button/Toggle.png)

**只读** · `real`：`size`

**工厂与方法** · `shapesFor(buttonSize)`、`squareShapesFor(buttonSize)`、`contentPaddingFor(buttonSize, hasStartIcon, hasEndIcon)`、`colors(overrides)`、`elevation(overrides)`
