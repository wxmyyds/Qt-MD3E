# Menu 菜单

[返回组件总览](../components.md) · [Menu.qml](../../src/components/Menu/Menu.qml)

从控件或指定坐标打开临时操作、单选或多选列表，支持分组和级联子菜单。菜单不自带触发按钮；从 FAB 展开相关操作时用 [FloatingActionButtonMenu](FloatingActionButtonMenu.md)。

官方依据（Material Design 3 Expressive）：[概览](https://m3.material.io/components/menus/overview) · [使用指南](https://m3.material.io/components/menus/guidelines) · [规格与令牌](https://m3.material.io/components/menus/specs) · [无障碍](https://m3.material.io/components/menus/accessibility)

## 用法

```qml
import QtQuick
import MD3E.Components as M

M.Button {
    id: trigger
    text: "文件操作"
    down: pressed || fileMenu.visible
    onClicked: fileMenu.open()
    Keys.onDownPressed: fileMenu.open()
    Keys.onUpPressed: fileMenu.open()

    M.Menu {
        id: fileMenu
        target: trigger
        items: [
            { text: "打开", iconName: "folder_open", trailingText: "Ctrl+O" },
            { text: "查看评论", iconName: "comment", badge: 3 },
            { text: "导出", groupBreak: "gap", children: [
                { text: "PDF 文档" }, { text: "图片", supportingText: "PNG 格式" }
            ] },
            { text: "打印", enabled: false, groupBreak: "divider" }
        ]
        onTriggered: path => console.log(path.join("/")) // 导出 → 图片：2/1
    }
}
```

与 Qt Quick Controls 同时使用时，建议如上加模块别名。触发控件负责点击、长按、右键和快捷键的绑定。对按钮绑定 `down` 可在打开期间保持按下外观。

## 公开接口

| 接口 | 行为 |
| --- | --- |
| `target: Item`、`items: var` | 必填，分别指定触发控件和非空菜单项数组。 |
| `open()` | 在点击或长按回调中以首次按下点为锚点，松手前移动不改变锚点。键盘或非指针调用以目标控件定位，不复用上次点击。 |
| `popup(x, y)` | 使用 `target` 的局部坐标。其他区域的右键位置可用 `area.mapToItem(target, point.position)` 转换。 |
| `close()`、`closed()` | 关闭全部层级，退出过渡完成后发出 `closed()`。`visible` 包括过渡过程，`opened` 表示入场完成。 |
| `valid`、`available` | 只读。前者检查数据、配色和选择模式，后者还要求菜单启用、目标启用且可见并已接入窗口。目标隐藏、禁用或被替换会关闭菜单。 |
| `triggered(path)`、`selectedPaths` | 激活叶项时发出从根到叶的零基索引数组。只读 `selectedPaths` 保存当前选中叶项的路径列表。 |

### 菜单项与选择

- 每项的 `text` 须为非空单行文字。`iconName`、`supportingText`、`trailingText`、`trailingIconName` 为可选字符串；`enabled` 和 `selected` 为可选布尔值。尾部文字不注册快捷键。
- `badge` 按 [Badge](Badge.md) 的值规则显示，但省略时不显示圆点。无效徽标值只隐藏徽标，不会使菜单无效。
- `children` 为同结构的非空数组，不可循环引用。父项用方向箭头代替尾部图标，只打开子菜单。`groupBreak` 可设为 `gap` 或 `divider`，在本项前分组，不可用于本层首项，不占索引。菜单项不支持嵌套独立操作控件。

`selectionMode` 应用于整棵菜单树。关闭再打开保留选择，不改写输入数据。更新时替换整个 `items` 数组；替换数组或改变模式会关闭菜单并根据 `selected` 重置选择。

| 模式 | 激活叶项 | 初始选择 |
| --- | --- | --- |
| `action`（默认） | 开始关闭并发出 `triggered(path)` | 无 |
| `single` | 替换选择并关闭 | 按数组顺序深度优先取首个预选叶项 |
| `multiple` | 切换该项，保持打开 | 所有预选叶项 |

## 尺寸与布局

菜单默认从锚点向下、向尾侧展开，空间不足时优先翻侧，再限制到窗口内。子菜单始终以父菜单项为锚点。只读 `rtl` 根据目标的镜像设置及应用布局方向计算。

`Appearance.menu` 集中管理默认值，单位为 Qt 逻辑像素：

- 按最宽项计算面板宽度，默认范围 112～280，窗口边距 8。按下点和显式坐标不加偏移，控件锚点和级联面板间隔 4。正常外圆角 16，进入子菜单时父级变为 8，活动子菜单为 16。分组上下留白 2，组间空隙 2，相邻组的接合侧圆角为 8。
- 单行视觉高度至少 44，操作目标至少 48。菜单项左右各缩进 4，内部左右留白各 12，内容间距 8，首尾图标 20。普通项圆角 4，首尾项朝向组外的一侧为 12，选中项四角均为 12。主文字和尾部文字用 `labelLarge`，辅助文字用 `bodySmall`。

**规格取舍：** 官网垂直菜单尺寸图明确标出图文间距 8，`md.comp.menus.menu-item.between-space` 令牌指向 12。这里按垂直菜单图示使用 8；可通过 `Appearance.menu.spacing` 调整。

## 配色与状态

| `variant` | 背景 / 主文字 / 次要内容 | 选中背景 / 内容 |
| --- | --- | --- |
| `standard`（默认） | `surfaceContainerLow` / `onSurface` / `onSurfaceVariant` | `tertiaryContainer` / `onTertiaryContainer` |
| `vibrant` | `tertiaryContainer` / `onTertiaryContainer` / `onTertiaryContainer` | `tertiary` / `onTertiary` |

默认角色随浅色和深色主题更新。可覆盖 `containerColor`、`contentColor`、`secondaryColor`、`selectedContainerColor`、`selectedContentColor` 和 `focusIndicatorColor`（默认 `secondary`）。禁用内容用当前项内容色的 38% 不透明度（`Appearance.menu.disabledOpacity`）。禁用且已选中时 `standard` 的选中底色也降至 38%，`vibrant` 保留选中底色。

选中项同时以形状、颜色和对勾标识。单选和多选都不为未选项留空列。没有前置图标时，未选项文字从 16 开始，选中后对勾展开，文字移到 44；已有前置图标的项在原位切换图标和对勾，不叠加第二列。RTL 从右侧计算。面板按可能出现的最宽内容测量，切换选择不改变面板宽度。

- 主菜单与子菜单从锚点展开，缩放比例从 80% 过渡到 100%，不透明度独立变化。关闭时反向缩放，淡出后移除面板。
- 本组件使用分段曲线近似弹簧动效。缩放、圆角和对勾占宽使用 FastSpatial（刚度 800、阻尼比 0.6、350 ms），不透明度和选中底色使用 FastEffects（刚度 3800、阻尼比 1、150 ms）。
- 悬停和聚焦分别显示 8%、10% 状态层；指针按下时由 10% 有界涟漪接管，淡出完成前不叠加状态层。菜单不压暗背景，点击外部关闭且不穿透。

## 交互与无障碍

- 打开时聚焦首项，只有键盘导航显示焦点环。鼠标悬停独立显示悬停底色，不给普通项转移焦点；鼠标或触摸打开子菜单时也不显示焦点环。上下键或 Tab / Shift+Tab 循环，Home / End 到首尾，输入首字母查找下一匹配项。禁用项可以获得焦点但不能激活。分组空隙和分隔线不接受焦点。分隔线复用 [Divider](Divider.md)，两端按菜单行的内边距缩进，默认线厚 1、颜色 `outlineVariant`。
- 单击、触摸、空格、Return 或数字键盘 Enter 激活。带子菜单的父项以实心三角形标识，RTL 下方向反转。悬停父项默认 200 ms 后展开，键盘操作取消待处理的悬停。子菜单打开期间，对应父项保持浅色高亮，逐级返回时依次解除。该高亮不表示选中，也不触发焦点环。左右键进入或退出子菜单，RTL 下反向。Esc 或系统返回键逐级关闭，全部关闭后焦点返回可用的目标。
- 面板和菜单项分别使用 `Accessible.PopupMenu` 和 `Accessible.MenuItem`。名称采用可见文字，辅助信息、徽标原值和禁用提示放在描述中；选项暴露勾选状态，装饰图标不单独朗读。

## Gallery 与限制

Gallery 的「菜单」页提供标准操作、分组操作、单选、多选和长列表示例，可切换两种配色和 RTL。标准操作使用分隔线，分组操作使用间隙，二者均为 `action` 模式。选择「分组操作 → 更多操作 → 导出」可检查三级菜单。

高度不足时列表可滚动，分组空隙改用分隔线。可滚动时指示条常驻在尾侧，避开上下圆角，RTL 时在左侧；内容放得下时隐藏。键盘焦点自动滚入视野。长文字超宽省略。当左右都放不下子菜单时，面板限制在窗口内，可能覆盖上级；紧凑窗口建议减少层级。组件不实现搜索框、底部面板或系统原生菜单。
