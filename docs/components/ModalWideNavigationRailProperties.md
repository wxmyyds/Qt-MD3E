# ModalWideNavigationRailProperties 模态导航轨关闭策略

[组件总览](../components.md) · [概览](https://m3.material.io/components/navigation-rail/overview) · [指南](https://m3.material.io/components/navigation-rail/guidelines) · [规格](https://m3.material.io/components/navigation-rail/specs) · [无障碍](https://m3.material.io/components/navigation-rail/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) · [Compose 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) · [C++ 源码](../../src/components/ModalWideNavigationRailProperties/ModalWideNavigationRailProperties.cpp)

![宿主示例：展开的模态导航轨与外部遮罩](../screenshots/WideNavigationRail/Modal.png)

作为 [ModalWideNavigationRail](ModalWideNavigationRail.md) 的 `expandedProperties` 使用。`shouldDismissOnBackPress: bool` 和 `shouldDismissOnClickOutside: bool` 默认均为 `true`，分别控制原生悬浮层收到 Esc / 返回键和外部按下时是否调用 `state.collapse()`。

未启用其中一项时，相应操作不关闭弹层。若关闭两种自动退出方式，请保留有可读名称、可通过键盘操作的关闭按钮，在回调中调用 `state.collapse()`。
