# OutlinedToggleButtonDefaults

[ToggleButton 用法与交互](ToggleButton.md) · [M3 规格](https://m3.material.io/components/buttons/specs) · [QML 源码](../../src/components/OutlinedToggleButtonDefaults/OutlinedToggleButtonDefaults.qml) · [示例场景](../../tools/screenshots/Button/Toggle.qml)

描边款通过 `border(enabled, checked, buttonSize)` 计算当前描边；选中返回 `null`。

![ToggleButton · OutlinedToggleButtonDefaults 的使用场景](../screenshots/Button/Toggle.png)

**只读** · `real`：`size`

**工厂与方法** · `shapesFor(buttonSize)`、`squareShapesFor(buttonSize)`、`contentPaddingFor(buttonSize, hasStartIcon, hasEndIcon)`、`colors(overrides)`、`border(enabled, checked, buttonSize)`
