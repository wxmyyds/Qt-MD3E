# ModalSideSheet 模态侧边面板

[组件总览](../components.md) · [概览](https://m3.material.io/components/side-sheets/overview) · [指南](https://m3.material.io/components/side-sheets/guidelines) · [规格](https://m3.material.io/components/side-sheets/specs) · [无障碍](https://m3.material.io/components/side-sheets/accessibility) · [源码](../../src/components/ModalSideSheet/ModalSideSheet.qml)

在当前 Qt 窗口末端显示补充操作，适合无法给标准面板预留正文宽度的紧凑布局。与 [SideSheet](SideSheet.md) 一样，这是项目确认的 Qt 接口；[Compose Material 3](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) 1.5.0 和 1.6.0-alpha03 均没有对应的 Side sheets API。

```qml
import QtQuick
import MD3E.Components as M

Item {
    width: 420; height: 600
    M.Button { text: "筛选"; onClicked: loader.active = true }
    Loader {
        id: loader
        active: false
        sourceComponent: M.ModalSideSheet {
            headline: Text { text: "筛选" }
            content: Text { text: "选择要显示的项目"; wrapMode: Text.Wrap }
            onDismissRequest: loader.active = false
        }
    }
}
```

## 接口与行为

- `sheetState` 默认是 [SheetState](SheetState.md)，创建后自动从 Hidden 打开到 Expanded。关闭按钮、遮罩和返回键直接请求隐藏，尊重 `confirmValueChange`。宿主可以在 `onDismissRequest` 中卸载 Loader。程序 `hide()` 不发用户关闭通知，需等待隐藏完成再卸载。
- `properties.shouldDismissOnClickOutside` 和 `properties.shouldDismissOnBackPress` 默认 true，分别控制遮罩点击和 Esc / 返回。关闭这些选项不会取消遮罩对背景交互的拦截。`scrimColor` 默认 32% 的 `scrim`，透明度过渡使用 DefaultEffects 200 ms。
- `sheetWidth` 默认 256 dp、上限 400 dp。默认全高贴右，RTL 贴左。`shape` 默认 16 dp，仅靠正文的两角圆润；`detached: true` 时四角圆润，四周留 16 dp。默认 `containerColor` 为 `surfaceContainerLow`，`tonalElevation` 为 0。官网模态标高为 level 1，按已确认的视觉方案以容器色和遮罩区分层次，不额外绘制阴影。
- `headline`、`navigationIcon`、`content`、`actions`、`contentColor`、`headlineColor`、`iconColor`、`dividerColor` 和 `showDivider` 与[标准款](SideSheet.md)一致，但不画正文侧竖线。标题使用 Title Large 22/28，正文独立纵向滚动。入场 500 ms、退出 350 ms，不支持水平滚动、侧滑或 Android 预测返回。
- 容器为 Dialog，始终提供可访问的关闭按钮。打开后聚焦首个可用操作，Tab / Shift+Tab 在弹层内循环；空格、Enter 激活按钮。悬停、按压、焦点和禁用反馈复用标准图标按钮。确认关闭后面板内的操作立即停用，遮罩继续拦截背景输入直到退出结束。关闭时仅当前持有焦点的弹层恢复原入口，避免抢走上层窗口的焦点。键盘与鼠标反馈分开处理。
