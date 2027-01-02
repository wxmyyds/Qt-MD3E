# ElevatedButton

[Button 用法与交互](Button.md) · [M3 规格](https://m3.material.io/components/buttons/specs) · [C++ 声明](../../src/components/ElevatedButton/ElevatedButton.h) · [实现](../../src/components/Button/ButtonBase.cpp) · [示例场景](../../tools/screenshots/Button/Variants.qml)

适合需要从纹理背景中突出的次要操作。surfaceContainerLow 容器搭配 primary 标签，静止标高 1 dp，悬停 3 dp。

![Button · ElevatedButton 的使用场景](../screenshots/Button/Variants.png)

**必填** · `var`：`onClick`

**默认插槽** · `content`

**属性**

- `var`：`shape`、`border`、`contentPadding`
- `ButtonShapes`：`shapes`
- `ButtonColors`：`colors`
- `ButtonElevation`：`elevation`
- `QtObject`：`interactionSource`
- `real`：`minContainerWidth`、`minContainerHeight`
