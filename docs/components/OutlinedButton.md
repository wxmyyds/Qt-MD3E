# OutlinedButton

[Button 用法与交互](Button.md) · [M3 规格](https://m3.material.io/components/buttons/specs) · [C++ 声明](../../src/components/OutlinedButton/OutlinedButton.h) · [实现](../../src/components/Button/ButtonBase.cpp) · [示例场景](../../tools/screenshots/Button/Variants.qml)

次要操作使用透明容器和 outlineVariant 外框。默认描边由 `ButtonDefaults.outlinedButtonBorder(enabled, height)` 计算，禁用描边不透明度为 10%。

![Button · OutlinedButton 的使用场景](../screenshots/Button/Variants.png)

**必填** · `var`：`onClick`

**默认插槽** · `content`

**属性**

- `var`：`shape`、`border`、`contentPadding`
- `ButtonShapes`：`shapes`
- `ButtonColors`：`colors`
- `ButtonElevation`：`elevation`
- `QtObject`：`interactionSource`
- `real`：`minContainerWidth`、`minContainerHeight`
