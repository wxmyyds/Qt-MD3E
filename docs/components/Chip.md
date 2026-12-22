# Chip 标签

[组件总览](../components.md) · 官方 [Overview](https://m3.material.io/components/chips/overview) · [Specs](https://m3.material.io/components/chips/specs) · [Guidelines](https://m3.material.io/components/chips/guidelines) · [Accessibility](https://m3.material.io/components/chips/accessibility)

`MD3E.Components.Chip` 采用 M3 Expressive 的两种变体。`filter` 用于从一组条件中筛选内容；`input` 表示用户输入的项目，例如收件人。辅助操作和建议使用现有的 [Button](Button.md)（`size: "extraSmall"`），不提供旧版 Assist 或 Suggestion 变体。

## 筛选内容

```qml
import QtQuick
import MD3E.Components as M

Flow {
    width: 300
    spacing: 8
    M.Chip { text: "照片"; iconName: "image"; checked: true }
    M.Chip { text: "视频"; iconName: "videocam" }
    M.Chip { text: "收藏"; iconName: "favorite" }
}
```

默认各项可独立切换。单选时在同一个父项下为组内每个 Chip 设置 `autoExclusive: true`，不同组使用不同的父项。提供组标题或明确的操作上下文；同一页面避免混用单选和多选筛选组。建议标签简短、相邻可见容器间隔 8，空间不足时优先换行。横向滚动由宿主布局提供，并应提供查看全部的方式。

## 表示输入内容

```qml
import QtQuick
import MD3E.Components as M

Flow {
    width: 320
    spacing: 8
    ListModel {
        id: recipients
        ListElement { name: "林晓" }
        ListElement { name: "陈青" }
    }
    Repeater {
        model: recipients
        delegate: M.Chip {
            required property string name
            required property int index
            variant: "input"
            text: name
            iconName: "person"
            trailingText: "移除" + name
            onRemoveRequested: recipients.remove(index)
        }
    }
}
```

## 公开接口

| 属性或信号 | 行为 |
| --- | --- |
| `text`、`font` | 必填非空单行标签，默认 `labelLarge`，宽度不足时省略，保留完整无障碍名称 |
| `variant`、`elevated` | 默认 `filter`、描边样式；仅筛选型允许抬升，用于图片或动态背景 |
| `iconName`、`avatarSource` | 前置 Material Symbol 或头像 URL，二者互斥。仅输入型允许头像，居中裁成圆形 |
| `checked`、`showCheckmark` | 选中状态及是否显示勾号。默认显示勾号；筛选型替换或补入前置图标，输入型仅替换已有图标或头像 |
| `trailingAction` | 筛选型可用 `none`（默认）、`menu`、`remove`；输入型固定为 `remove` |
| `trailingText`、`compactMenu` | 独立尾部操作的无障碍名称。仅菜单允许紧凑模式；打开后整片请求菜单，不自动改变选择 |
| `clicked`、`toggled` | 主操作激活和交互切换信号。尾部操作不会触发主操作 |
| `menuRequested()`、`removeRequested()` | 宿主打开 [Menu](Menu.md) 或更新数据。菜单选择、编辑、排序和跨字段移动不由 Chip 管理 |
| `dragged`、`enabled`、`valid` | 拖动反馈由宿主设置，拖动或禁用时不接受用户操作。组合无效时只读 `valid` 为假并默认隐藏 |
| 颜色覆盖 | `containerColor`、`contentColor`、`outlineColor`、`stateLayerColor`、`rippleColor`、`focusIndicatorColor`、`shadowColor` |

## 尺寸与反馈

默认尺寸见 [Appearance.chip](../../src/theme/Appearance.qml)。容器高 32，触控目标至少 48×48。独立尾部操作占用末端 48，双操作可见容器最窄 88，布局至少预留 96×48；不要用可见高度强制缩小控件。RTL 时尾部在左，勾号不镜像。普通圆角 12，选中时为全圆角，人物头像款在未选时也为全圆角；按下主操作时变为 8。项目采用快速空间动效（350 ms）过渡圆角、快速效果动效（150 ms）过渡底色和标签颜色。

官方对比表与尺寸图的图标侧边距不完全一致，这里采用 Expressive 尺寸图及对应令牌：普通筛选型两侧各 16，输入型无前置图标时起始侧 12，图标侧 8，头像侧 4。图标 18、头像 24，内容间距 4。

| 状态 | 默认表现 |
| --- | --- |
| 未选 | `outlineVariant` 描边 1，内容 `onSurfaceVariant`；抬升款无描边、底色 `surfaceContainerLow` |
| 选中 | `secondaryContainer` 底色和 `onSecondaryContainer` 内容，无描边 |
| 悬停、键盘聚焦 | 内容色状态层 8%、10%；键盘焦点环 `secondary`，厚 3，尾部操作单独显示圆形焦点环 |
| 按下、拖动 | 10% 有界涟漪，不叠加状态层；拖动态为 16% 状态层和投影 |
| 禁用 | `onSurface` 内容或头像 38%，未选描边和普通选中填充 10%，抬升筛选标签的禁用填充 12%，无交互反馈或投影 |

标高不直接等于新增投影。依据官方配置图和已确认的项目方案，普通款悬停只显示状态层；抬升款保留静止投影，悬停增强，按下不加深。拖动投影可以延伸到容器外，宿主应预留空间。

## 键盘与无障碍

Tab / Shift+Tab 访问主操作和独立尾部操作。方向键按同一父项下的 Chip 顺序移动焦点，跳过禁用、隐藏和拖动项，左右键随 RTL 镜像。空格或回车激活当前操作。输入型在焦点内按 Backspace 或 Delete 请求移除；光标处于外部输入框时的退格行为由输入框处理。

主操作以标签为名，通常使用按钮角色，单选使用单选按钮角色。独立尾部操作有自己的按钮角色和名称。已检查键盘、名称及选中属性，尚未用真实读屏软件验证播报。参见 [Gallery 示例](../../tools/gallery/ChipExample.qml)。
