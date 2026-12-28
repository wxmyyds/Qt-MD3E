# FloatingToolbarExitDirection 出屏方向

[概览](https://m3.material.io/components/toolbars/overview) · [规格与令牌](https://m3.material.io/components/toolbars/specs) · [指南](https://m3.material.io/components/toolbars/guidelines) · [无障碍](https://m3.material.io/components/toolbars/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/FloatingToolbarExitDirection) · [源码](../../src/components/FloatingToolbarExitDirection/FloatingToolbarExitDirection.qml) · [组件总览](../components.md)

![宿主示例：横向悬浮栏的展开与收起，整栏出屏是独立行为](../screenshots/Toolbars/Horizontal.png)

对应 Compose Material 3 1.5.0 value class 的四个值，以 QML 枚举表达：

| 值 | 行为 |
| --- | --- |
| Bottom | 向父区域底部移出 |
| Top | 向父区域顶部移出 |
| Start | 向逻辑起侧移出，LTR 为左、RTL 为右 |
| End | 向逻辑尾侧移出，LTR 为右、RTL 为左 |

使用于 FloatingToolbarDefaults.ExitAlwaysScrollBehavior.exitDirection。正文观察轴仍是纵向，方向只控制栏的移出轴与符号。无自身外观、焦点、动画或事件，示例见 [FloatingToolbarScrollBehavior](FloatingToolbarScrollBehavior.md)。
