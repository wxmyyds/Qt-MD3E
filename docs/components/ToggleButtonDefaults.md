# ToggleButtonDefaults

[ToggleButton 用法与交互](ToggleButton.md) · [M3 规格](https://m3.material.io/components/buttons/specs) · [QML 源码](../../src/components/ToggleButtonDefaults/ToggleButtonDefaults.qml) · [示例场景](../../tools/screenshots/Button/Toggle.qml)

为普通切换按钮提供色彩、标高与五档形状。`size` 默认指向 `ToggleButtonSize.small`；`icon` 插槽会参与内距选择。

![ToggleButton · ToggleButtonDefaults 的使用场景](../screenshots/Button/Toggle.png)

**只读** · `real`：`minWidth`、`minHeight`、`size`、`iconSize`、`iconSpacing`

**工厂与方法** · `shapes(overrides)`、`shapesFor(buttonSize)`、`squareShapesFor(buttonSize)`、`contentPaddingFor(buttonSize, hasStartIcon, hasEndIcon)`、`iconSizeFor(buttonSize)`、`iconSpacingFor(buttonSize)`、`textStyleFor(buttonSize)`、`colors(overrides)`、`elevation(overrides)`
