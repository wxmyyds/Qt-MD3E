# SideSheet 标准侧边面板

[ModalSideSheet](ModalSideSheet.md) · [SheetState](SheetState.md) · [C++ 声明](../../src/components/SideSheet/SideSheet.h) · [共享实现](../../src/components/SideSheet/SideSheetPanel.cpp) · [截图](../screenshots/SideSheet/Standard.png)

M3 官网：[Side sheets Overview](https://m3.material.io/components/side-sheets/overview) · [Guidelines](https://m3.material.io/components/side-sheets/guidelines) · [Specs](https://m3.material.io/components/side-sheets/specs) · [Accessibility](https://m3.material.io/components/side-sheets/accessibility)

Compose Material 3 1.5.0 没有独立 SideSheet API；本类型是项目确认的 Qt 扩展，外观按 M3 Side Sheets 规格实现。标准款占用末端横向空间，不拦截正文输入。

![标准 SideSheet](../screenshots/SideSheet/Standard.png)

公开属性包括 `sheetState`、`sheetWidth`（默认 256、最大 400 dp）、`detached`、`showDivider`、`headline`、`navigationIcon`、`content`、`actions`、`shape`、`containerColor`、`contentColor`、`headlineColor`、`iconColor`、`dividerColor` 和 `tonalElevation`。`headline`、`content`、`actions` 均为 Component 插槽；关闭按钮由面板提供。

`sheetState` 默认只允许 Hidden / Expanded；没有半展开。Qt 使用 `sheetState` 而不使用 Compose 的 `state`，避免与 `QQuickItem.state` 冲突。标准底色为 `surface`，默认宽度按宿主可用空间收窄，RTL 时面板位于另一端。
