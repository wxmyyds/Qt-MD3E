# Dialog 对话框

用来完成一项必须由用户处理的任务，例如确认清空列表或保存编辑。只需告知、不要求回应的信息不应打断当前操作。

核对依据：Material Design 3 Dialogs 的 [Overview](https://m3.material.io/components/dialogs/overview)、[Specs](https://m3.material.io/components/dialogs/specs)、[Guidelines](https://m3.material.io/components/dialogs/guidelines) 和 [Accessibility](https://m3.material.io/components/dialogs/accessibility)。

## 基本对话框（Basic dialog）

警示、快速选择和确认是基本对话框的用途，不是独立变体。下面的警示示例要求用户明确选择操作。

```qml
import QtQuick
import MD3E.Components as M

Item {
    M.Button {
        text: "清空列表"
        onClicked: prompt.open()
    }
    M.Dialog {
        id: prompt
        alert: true
        iconName: "delete"
        title: "清空通知列表？"
        supportingText: "此操作不会影响之后的提醒。"
        cancelText: "取消"
        confirmText: "清空"
        onAccepted: console.log("用户确认清空")
    }
}
```

## 全屏对话框（Full-screen dialog）

全屏对话框覆盖当前窗口的整个应用内容区，不创建额外窗口，也不切换操作系统的全屏模式。下面以编辑提醒为例。

**项目取舍**：M3 建议仅在紧凑宽度使用全屏对话框，在中等和展开宽度使用基本对话框。本库由调用方显式指定变体，不根据窗口宽度自动切换。需要响应式布局时，由应用根据自身布局选择 `variant`。

应用持有已保存值和草稿。打开前初始化草稿，确认时保存，放弃时还原。`dirty` 只控制是否询问，不复制或回滚业务数据。

```qml
import QtQuick
import MD3E.Components as M

Item {
    id: page
    property bool saved: false
    M.Button {
        text: "编辑提醒"
        onClicked: {
            draft.checked = page.saved
            editor.open()
        }
    }
    M.Dialog {
        id: editor
        variant: "fullScreen"
        title: "活动提醒"
        confirmText: "保存"
        cancelText: "取消"
        closeText: "关闭"
        dirty: draft.checked !== page.saved
        discardTitle: "放弃更改？"
        discardText: "放弃更改"
        keepEditingText: "继续编辑"
        onAccepted: page.saved = draft.checked
        onRejected: draft.checked = page.saved
        M.CheckBox { id: draft; text: "接收活动提醒" }
    }
}
```

## 接口与关闭规则

| 接口 | 行为 |
| --- | --- |
| `variant` | 默认 `"basic"`（基本对话框）。`"fullScreen"`（全屏对话框）始终铺满宿主窗口，不受 `preferredWidth` 限制。调整窗口大小不切换变体，也不重建正文。 |
| `title`、`supportingText`、`iconName` | 可选标题、纯文本说明、基本对话框的图标。标题和说明都为空时必须提供 `Accessible.name`。 |
| `content` | 默认属性，接受一个有隐式高度的 Item。多个子项可放入 Column；组件管理正文宽度和纵向滚动。 |
| `confirmText`、`cancelText`、`closeText` | 基本对话框默认 OK，全屏对话框默认 Save；取消默认 Cancel，全屏关闭图标名称默认 Close。空取消文本表示仅保留确认，适合单纯告知。按钮文字应简短且不含换行。 |
| `alert`、`dismissOnClickOutside` | 均默认 false。默认允许 Esc。基本对话框可显式开启点击遮罩关闭；全屏对话框没有遮罩。警示仅限基本对话框，必须选择操作，Esc 和遮罩不关闭。仅有确认的警示不能禁用该操作。 |
| `confirmEnabled`、`validate` | 基本对话框的确认默认启用。全屏保存按钮始终可用，不受 `confirmEnabled` 影响；只读 `canConfirm` 表示当前变体是否允许尝试提交。两种变体均可设置无参数同步校验函数，返回 true 才确认，失败保留表单。由调用方在字段附近显示错误。编辑任务宜保留可用的保存操作并在提交时校验。 |
| `dirty`、`discardTitle`、`discardText`、`keepEditingText` | 全屏对话框有未保存的修改时，点击关闭图标、按 Esc 或调用 `reject()` 会打开基本对话框询问是否放弃修改。继续编辑或 Esc 只关闭上层确认，放弃才取消本次任务。 |
| `valid`、`opened`、`fullScreen` | 只读，分别表示配置有效、主弹层已展开、当前使用全屏布局。关闭、隐藏或禁用宿主时应用应自行管理草稿生命周期。 |
| `open()`、`accept()`、`reject()` | 在所属窗口打开、尝试确认、请求取消。重复调用不会重复提交。无效配置或宿主不可见、禁用时不打开。 |
| `accepted()`、`rejected()`、`closed()` | 确认、取消在开始关闭时通知；主弹层退出结束发出 closed，适合释放窗口或再次打开。 |

## 外观、尺寸与反馈

默认尺寸在 `Appearance.dialog`，单位为 Qt 逻辑像素。两种布局共用文字按钮、图标按钮和主题反馈，保留悬停状态层、按下涟漪、键盘焦点环、禁用色与至少 48×48 的按钮热区。两者都不额外绘制投影。

- 基本对话框默认居中，`preferredWidth` 默认 360，常规宽度限制为 280–560。宽窗左右留 56，紧凑窗口留 24，空间不足时按可用宽度缩小。圆角 28，内边距 24。可选图标 24，与标题间隔 16；有图标时标题居中，否则起始对齐。标题 headlineSmall，正文 bodyMedium，间隔 16；正文与操作区相隔 24。操作用 labelLarge，间距 8，确认靠尾端，RTL 镜像。空间不足时竖排且确认在上，单个长标签可换行。
- 全屏对话框无圆角，顶部为关闭图标、titleLarge 标题和确认按钮。长标题单行省略，完整说明宜放在正文。官方尺寸图标 64，表格和标题栏令牌均为 56，项目采用 56。配色图说明与令牌有差异，采用全屏容器和标题栏令牌 surface，滚动后栏色 surfaceContainer，回到顶部恢复 surface。正文从标题栏下沿开始滚动，上下各 24 的内边距随正文滚动。560 的最大宽度只约束基本对话框。
- 基本对话框容器使用 surfaceContainerHigh，遮罩用 32% scrim。`containerColor`、`fullScreenColor`、`scrolledHeaderColor`、`scrimColor` 可分别覆盖。标题与关闭图标 `titleColor` 为 onSurface，说明 `supportingColor` 为 onSurfaceVariant，装饰图标 `iconColor` 为 secondary，操作 `actionColor` 为 primary。正文滚动边界复用 [Divider](Divider.md)，`Appearance.dialog.divider` 默认引用公共线厚（1）。保留对话框的 `dividerColor`（默认 outline），不改为普通分隔线的 outlineVariant。
- 面板入场从 90% 展开并淡入，退出淡出，遮罩随弹层淡入淡出。空间与效果时长沿用主题 350/150 ms，为项目映射，不要求宿主配置特定渲染后端。

## 键盘与无障碍

打开聚焦首个可交互项，Tab 和 Shift+Tab 在弹层内循环，空格或回车触发当前操作，关闭后恢复到仍可用的触发项。警示采用 Guidelines 中要求明确选择操作的例外，其他对话框按 Accessibility 的 Esc 规则。标题和操作区固定，正文支持滚轮、拖动、Page Up / Page Down，键盘聚焦正文控件时将其滚入可见区域。

面板使用 Qt 的 `Accessible.Dialog` 角色，名称依次取显式无障碍名称、标题、说明。自定义控件由调用方提供名称和输入反馈。未用真实读屏软件验证播报。应为固定区域预留足够高度，避免在极矮窗口同时使用多行标题和冗长操作；不提供系统级窗口或异步提交协调。

实现：`src/components/Dialog/`。Gallery：`tools/gallery/DialogExample.qml`，选择“全屏对话框”，点击“打开全屏对话框”即可覆盖主窗口，包括导航和属性面板。关闭后返回原页面。
