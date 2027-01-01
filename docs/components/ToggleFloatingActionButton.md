# ToggleFloatingActionButton

[FloatingActionButtonMenu 用法与交互](FloatingActionButtonMenu.md) · [M3 规格](https://m3.material.io/components/fab-menu/specs) · [C++ 源码](../../src/components/ToggleFloatingActionButton/ToggleFloatingActionButton.cpp) · [示例场景](../../tools/screenshots/FloatingActionButtonMenu/Variants.qml)

使用 `checked` 绑定菜单是否展开；`onCheckedChange` 只请求切换。容器尺寸、圆角和图标属性接受由选中进度计算结果的函数，图标放在默认插槽。

![FloatingActionButtonMenu · ToggleFloatingActionButton 的使用场景](../screenshots/FloatingActionButtonMenu/Variants.png)

**必填**

- `bool`：`checked`
- `var`：`onCheckedChange`

**默认插槽** · `content`

**属性**

- `var`：`containerColor`、`containerSize`、`containerCornerRadius`、`iconColor`、`iconSize`
- `int`：`contentAlignment`
- `QtObject`：`interactionSource`
- `real`：`checkedProgress`
