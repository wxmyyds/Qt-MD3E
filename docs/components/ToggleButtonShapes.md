# ToggleButtonShapes

[ToggleButton 用法与交互](ToggleButton.md) · [M3 规格](https://m3.material.io/components/buttons/specs) · [QML 源码](../../src/components/ToggleButtonShapes/ToggleButtonShapes.qml) · [示例场景](../../tools/screenshots/Button/Toggle.qml)

按下先应用 `pressedShape`，释放后由 `checked` 在 `checkedShape` 与 `shape` 之间选择。可通过 `squareShapesFor()` 交换方圆与全圆的静止状态。

![ToggleButton · ToggleButtonShapes 的使用场景](../screenshots/Button/Toggle.png)

**属性** · `var`：`shape`、`pressedShape`、`checkedShape`

**方法** · `copy(overrides)`
