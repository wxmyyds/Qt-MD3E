# ModalSideSheet 模态侧边面板

[SideSheet](SideSheet.md) · [SheetState](SheetState.md) · [C++ 声明](../../src/components/ModalSideSheet/ModalSideSheet.h) · [共享实现](../../src/components/SideSheet/SideSheetPanel.cpp) · [截图](../screenshots/SideSheet/Modal.png)

`ModalSideSheet` 是项目确认的 Qt 扩展；Compose Material 3 1.5.0 与 1.6.0-alpha03 均未公开独立 SideSheet API。它在 Overlay 中贴末端显示面板，并用 scrim 阻止背景交互。

![模态 SideSheet](../screenshots/SideSheet/Modal.png)

接口与 [SideSheet](SideSheet.md) 一致，另提供 `properties`（关闭策略）和 `scrimColor`。`sheetState`、`sheetWidth`、`detached`、内容插槽、分隔线与关闭回调仍由项目接口控制。默认 `sheetWidth` 为 256 dp、上限 400 dp，默认圆角 16 dp（正文侧），`containerColor` 为 `surfaceContainerLow`。

Qt 适配记录：`sheetState` 统一替代 Compose 参数名 `state`，防止遮蔽 Qt Quick 原生状态机属性；`onDismissRequest` 是 QML 信号处理器。SideSheet 的独立类型、状态和分隔线均是项目扩展，不声称为 Compose API。
