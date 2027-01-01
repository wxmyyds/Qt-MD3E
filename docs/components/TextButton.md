# TextButton

[Button 用法与交互](Button.md) · [M3 规格](https://m3.material.io/components/buttons/specs) · [C++ 声明](../../src/components/TextButton/TextButton.h) · [实现](../../src/components/Button/ButtonBase.cpp) · [示例场景](../../tools/screenshots/Button/Variants.qml)

用于对话框和卡片内的低强调操作。透明背景、primary 文字，固定形状下水平内距 12 dp，无独立投影。

![Button · TextButton 的使用场景](../screenshots/Button/Variants.png)

**必填** · `var`：`onClick`

**默认插槽** · `content`

**属性**

- `var`：`shape`、`border`、`contentPadding`
- `ButtonShapes`：`shapes`
- `ButtonColors`：`colors`
- `ButtonElevation`：`elevation`
- `QtObject`：`interactionSource`
- `real`：`minContainerWidth`、`minContainerHeight`
