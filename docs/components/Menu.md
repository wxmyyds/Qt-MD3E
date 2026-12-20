# Menu 菜单

`MD3E.Components.Menu` 是 M3 Expressive 垂直菜单，用于临时展示操作、单选或多选列表。支持锚点、右键坐标、分组和级联子菜单。它不自带触发按钮；从悬浮按钮展开一组相关操作时请使用 [FloatingActionButtonMenu](FloatingActionButtonMenu.md)。

参考：[概览](https://m3.material.io/components/menus/overview) · [规格](https://m3.material.io/components/menus/specs) · [使用指南](https://m3.material.io/components/menus/guidelines) · [无障碍](https://m3.material.io/components/menus/accessibility)。

## 接入

```qml
import QtQuick
import MD3E.Components as MD

MD.Button {
    id: trigger
    text: "文件操作"
    down: pressed || fileMenu.visible
    onClicked: fileMenu.open()
    Keys.onDownPressed: fileMenu.open()
    Keys.onUpPressed: fileMenu.open()

    MD.Menu {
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

## 接口与选择状态

- `target: Item` 和 `items: var` 必填。在 `target` 的点击或长按回调中调用 `open()`，菜单以鼠标或触摸首次按下的位置为锚点，松手前的移动不改变锚点。键盘或非指针方式调用 `open()` 时以目标控件定位，不复用上一次点击。`popup(x, y)` 显式指定 **target 的局部坐标**。右键区域不在目标内时，用 `area.mapToItem(target, point.position)` 转换。菜单默认从锚点向下、向尾侧展开，空间不足时优先翻侧，再限制到窗口内；子菜单始终以父菜单项为锚点。`rtl` 根据目标的镜像设置及应用布局方向计算。
- `close()` 关闭全部层级。`visible` 包括过渡过程，`opened` 表示入场完成，退出完成发出 `closed()`。`valid` 表示数据及变体有效，`available` 还要求组件和目标可用，且目标位于窗口内。目标隐藏、禁用或被替换会关闭菜单。
- `items` 为非空数组。每项的 `text` 须为非空单行文字；可选 `iconName`、`supportingText`、`trailingText`、`trailingIconName`、`badge`（遵循 [Badge](Badge.md) 的值规则）、`enabled`、`selected`。尾部文字仅用于展示，不注册快捷键。
- `children` 为同结构的非空子项数组。父项显示方向箭头，仅打开子菜单；叶项激活时发出 `triggered(path)`，`path` 是从根到叶的零基索引数组。`groupBreak: "gap" | "divider"` 在该项前分组，不可用于本层首项，不占索引。菜单项不嵌套独立操作控件。
- `selectionMode` 应用于整个菜单树。只读 `selectedPaths` 保存选中的叶项路径。关闭再打开保留选择，不改写输入数据；更新数据应替换整个数组。替换 `items` 或改变模式会关闭菜单并根据 `selected` 重置选择。

| 模式 | 激活叶项 | 初始选择 |
| --- | --- | --- |
| `action`（默认） | 触发后关闭 | 无 |
| `single` | 替换选择并关闭 | 按数组顺序深度优先取首个预选叶项 |
| `multiple` | 切换该项，保持打开 | 所有预选叶项 |

## 颜色与外观

| `variant` | 背景 / 主文字 / 次要内容 | 选中背景 / 内容 |
| --- | --- | --- |
| `standard`（默认） | surfaceContainerLow / onSurface / onSurfaceVariant | tertiaryContainer / onTertiaryContainer |
| `vibrant` | tertiaryContainer / onTertiaryContainer / onTertiaryContainer | tertiary / onTertiary |

跟随明暗主题。可覆盖 `containerColor`、`contentColor`、`secondaryColor`、`selectedContainerColor`、`selectedContentColor` 和 `focusIndicatorColor`。禁用内容用当前项内容色的 38% 不透明度（`Appearance.menu.disabledOpacity`）。禁用且已选中时 Standard 的选中底色也降至 38%，Vibrant 保留选中底色。选中项同时以形状、颜色和对勾标识。单选和多选都不为未选项留空列。没有前置图标时，未选项文字从 16 开始，选中后对勾展开，文字移到 44；已有前置图标的项在原位切换图标和对勾，不叠加第二列。RTL 从右侧计算。面板按可能出现的最宽内容测量，切换选择不改变面板宽度。

`Appearance.menu` 集中管理默认值，单位为 Qt 逻辑像素：

- 按最宽项计算面板宽度，默认范围 112～280，窗口边距 8。按下点和显式坐标不加偏移，控件锚点和级联面板间隔 4。正常外圆角 16，进入子菜单时父级变为 8，活动子菜单为 16。分组上下留白 2，组间空隙 2，相邻组的接合侧圆角为 8。
- 单行视觉高度至少 44，操作目标至少 48。菜单项左右各缩进 4，内部左右留白各 12，内容间距 8，首尾图标 20。普通项圆角 4，首尾项朝向组外的一侧为 12，选中项四角均为 12。主文字和尾部文字用 `labelLarge`，辅助文字用 `bodySmall`。
- 官网垂直菜单尺寸图明确标出图文间距 8，`md.comp.menus.menu-item.between-space` 令牌指向 12。这里按垂直菜单图示使用 8；可通过 `Appearance.menu.spacing` 调整。
- 主菜单与子菜单从锚点展开，缩放比例从 80% 过渡到 100%，透明度独立变化。关闭时反向缩放，淡出后移除面板。
- 本组件使用分段曲线近似弹簧动效。缩放、圆角和对勾占宽使用 FastSpatial（刚度 800、阻尼比 0.6、350 ms），透明度和选中底色使用 FastEffects（刚度 3800、阻尼比 1、150 ms）。
- 悬停和聚焦复用状态层；指针按下时由有界涟漪接管，淡出完成前不叠加状态层。菜单不压暗背景，点击外部关闭且不穿透。

## 导航、无障碍与限制

- 打开时聚焦首项，只有键盘导航显示焦点环。鼠标悬停独立显示悬停底色，不给普通项转移焦点；鼠标或触摸打开子菜单时也不显示焦点环。上下键或 Tab / Shift+Tab 循环，Home / End 到首尾，输入首字母查找下一匹配项。禁用项可以获得焦点但不能激活。分组空隙和分隔线不接受焦点。
- 单击、触摸、Space 或 Enter 激活。带子菜单的父项以实心三角形标识，RTL 下方向反转。悬停父项默认 200 ms 后展开，键盘操作取消待处理的悬停。子菜单打开期间，对应父项保持浅色高亮，逐级返回时依次解除。该高亮不表示选中，也不触发焦点环。左右键进入或退出子菜单，RTL 下反向。Esc 或系统返回键逐级关闭，全部关闭后焦点返回可用的目标。
- 面板和菜单项分别使用 `Accessible.PopupMenu` 和 `Accessible.MenuItem`。名称采用可见文字，辅助信息、徽标原值和禁用提示放在描述中；选项暴露勾选状态，装饰图标不单独朗读。
- 高度不足时列表可滚动，分组空隙改用分隔线。可滚动时指示条常驻在尾侧，避开上下圆角，RTL 时在左侧；内容放得下时隐藏。键盘焦点自动滚入视野。长文字超宽省略。当左右都放不下子菜单时，面板限制在窗口内，可能覆盖上级；紧凑窗口建议减少层级。组件不实现搜索框、底部面板或系统原生菜单。

Gallery 的「Menu 菜单」页提供标准操作、分组操作、单选、多选和长列表示例，可切换两种配色和 RTL。标准操作使用分隔线，分组操作使用间隙，二者均为 `action` 模式。选择「分组操作 → 更多操作 → 导出」可检查三级菜单。
