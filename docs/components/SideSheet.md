# SideSheet 标准侧边面板

[组件总览](../components.md) · [概览](https://m3.material.io/components/side-sheets/overview) · [指南](https://m3.material.io/components/side-sheets/guidelines) · [规格](https://m3.material.io/components/side-sheets/specs) · [无障碍](https://m3.material.io/components/side-sheets/accessibility) · [源码](../../src/components/SideSheet/SideSheet.qml)

在正文旁显示筛选、详情或上下文操作。标准款打开时为自己占用横向空间，背景仍可操作。需要阻止背景交互时使用 [ModalSideSheet](ModalSideSheet.md)。

**接口来源：** [Compose Material 3 公开 API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary) 及 1.5.0、1.6.0-alpha03 源码均未提供独立 Side sheets。以下是已确认的 Qt 项目接口，沿用现有面板状态和插槽约定，不是官方 Compose 组件或导航抽屉。

## 示例

```qml
import QtQuick
import MD3E.Components as M

Item {
    width: 760; height: 480
    Item {
        width: parent.width - sheet.width
        height: parent.height
        M.Button { text: "查看详情"; onClicked: sheet.state.show() }
    }
    M.SideSheet {
        id: sheet
        anchors.right: parent.right
        height: parent.height
        headline: Text { text: "照片信息" }
        content: Text { text: "杭州 · 西湖"; wrapMode: Text.Wrap }
        actions: M.Button { text: "完成"; onClicked: sheet.state.hide() }
    }
}
```

## 接口

| 属性或事件 | 默认值与用法 |
| --- | --- |
| `state` | 独立的 [SheetState](SheetState.md)，默认 Hidden，只使用 Hidden 和 Expanded |
| `backHandlerEnabled` | true；Esc / 返回键请求关闭 |
| `sheetWidth` | 面板表面宽度 256 dp，最大 400 dp；可用空间不足时收窄 |
| `detached` | false；为 true 时四周留 16 dp，四角圆角 16 dp |
| `showDivider` | true；显示标准贴边款的竖线，以及有底部操作时的水平分隔线 |
| `headline` | 可选 Component；根 Text 使用 Title Large，22/28、常规字重，单行省略 |
| `navigationIcon` | 可选前置操作模板；建议使用标准 [IconButton](IconButton.md)，宿主处理子页返回和图标方向 |
| `content` | 可选正文模板；根项获得扣除左右边距后的宽度，以自然高度参与滚动，其他排版由内容决定 |
| `actions` | 可选底部操作模板；使用有自然尺寸的按钮或 Row，按起始侧对齐，宽度应适合面板 |
| `shape` | 圆角半径，标准贴边款默认 0；悬离款默认 16 dp |
| `containerColor`、`contentColor` | 标准底色 `surface`，正文根 Text 使用 `onSurface`。复合内容自行绑定颜色 |
| `headlineColor`、`iconColor`、`dividerColor` | 标题与图标 `onSurfaceVariant`，分隔线按令牌用 `outline`，区别于颜色图中的 `outlineVariant` |
| `tonalElevation` | 默认 0；仅对 `surface` 叠加色调，不产生投影 |
| `onDismissRequest` | 用户关闭完成后通知一次；程序调用 `hide()` 不触发 |

## 布局、状态和交互

- 宿主提供高度并将面板放在末端，按动画中的 `implicitWidth` 给正文让位。不要把面板宽度固定为 `sheetWidth`。悬离时占位含两侧边距。RTL 时宿主把面板放在左侧并开启布局镜像；内部标题、关闭入口和操作顺序随之镜像。
- 官网宽度令牌为 256 dp，规格表给出上限 400 dp。标题区上侧与水平边距 24 dp，有返回按钮时起始侧 16 dp，标题与图标净间距 12 dp。底部操作区最小高 72 dp，按上 16、下 24 dp 的视觉间距对齐；交互热区可伸入留白。标题与底部操作固定，正文独立纵向滚动，支持滚轮、触摸、Page Up / Page Down，不能水平滚动。不要嵌套同方向滚动视口。
- 使用 `state.show()` / `expand()` 打开，`state.hide()` 关闭。入场 DefaultSpatial 500 ms，退出 FastSpatial 350 ms，均来自 [Appearance.sideSheet](../../src/theme/Appearance.qml)。可中途反向。没有半展开、手柄或侧滑关闭。确认回调可拒绝关闭。
- 容器使用 Dialog 语义，标题 Text 为 Heading。可用 `Accessible.name` 指定面板名称。采用无障碍章节要求，始终内置关闭按钮，优先于指南中的可选描述。图标 24 dp、触控区 48 dp；悬停、按下涟漪、禁用和键盘焦点环复用标准图标按钮，焦点环用 `secondary`、线宽 3 dp、间隔 2 dp。Tab / Shift+Tab 导航，空格或 Enter 激活。若提示已显示，Esc 先关闭提示。
- 标准款不锁定焦点。正文重排时，滚动区会将焦点项移回可视范围。确认关闭后面板停止接收操作；若焦点仍在面板内，隐藏后恢复到可用的原入口，不打断用户已转向正文的操作。窄至无法排下两枚图标时优先保留关闭入口；宿主应在正文空间不足前改用模态款。断点、筛选草稿和子页导航由宿主管理，Gallery 展示了实际切换方式。
