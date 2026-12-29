# FloatingActionButtonMenuItem

[FloatingActionButtonMenu 用法与交互](FloatingActionButtonMenu.md) · [M3 规格](https://m3.material.io/components/fab-menu/specs) · [QML 源码](../../src/components/FloatingActionButtonMenuItem/FloatingActionButtonMenuItem.qml) · [示例场景](../../tools/screenshots/FloatingActionButtonMenu/Variants.qml)

菜单中的独立动作。`text` 是必填插槽，可选 `icon`。高 56 dp，图标与文字间距 8 dp，默认 primaryContainer 背景，不带外投影。

![FloatingActionButtonMenu · FloatingActionButtonMenuItem 的使用场景](../screenshots/FloatingActionButtonMenu/Variants.png)

**必填**

- `var`：`onClick`
- `Component`：`text`

**属性**

- `Component`：`icon`
- `color`：`containerColor`、`contentColor`
- `QtObject`：`interactionSource`
