# Lists 列表

[组件总览](../components.md) · [列表项](ListItem.md) · [源码](../../src/components/List/List.qml) · [Gallery](../../tools/gallery/ListExample.qml)

官方依据（M3 Expressive）：[概览](https://m3.material.io/components/lists/overview) · [使用指南](https://m3.material.io/components/lists/guidelines) · [规格与令牌](https://m3.material.io/components/lists/specs) · [无障碍](https://m3.material.io/components/lists/accessibility)

`M.List` 基于 Qt Quick 的纵向 `ListView`，按需加载 `M.ListItem`。同一列表中的条目应采用一致的布局，便于浏览和操作。这里实现 Expressive 版本，标准与分段是视觉样式，不是两种选择模式。

## 示例

```qml
import QtQuick
import MD3E.Components as M

M.List {
    width: 360; height: 240
    Accessible.name: "选择阅读分类"
    variant: "segmented"
    selectionMode: "multiSelect"
    selectedIndexes: [1]
    model: ["文学", "历史", "科学"]
    delegate: M.ListItem {
        required property string modelData
        text: modelData
        iconName: "folder"
    }
    onActivated: i => console.log(i, selectedIndexes)
}
```

## 接口

| 属性或信号 | 说明 |
| --- | --- |
| `model`、`delegate` | 使用 Qt 的列表模型与委托。根委托为 `M.ListItem`，其 `index` 由视图提供，其他模型角色在委托中声明为 required 属性。显式分配视口宽高。 |
| `variant` | `standard`（默认，标准）或 `segmented`（分段）。默认底色 `surface`，标准列表行间无缝，分段列表行间留 2，宜放在与行底色有区别的表面上。 |
| `dividers` | 默认 false。标准列表可在相邻行间显示两端各缩进 16 的 [Divider](Divider.md)；与分段样式互斥。 |
| `selectionMode` | 下表五种模式之一，默认 `singleAction`。运行时切换模式清空选择和展开状态。 |
| `selectedIndexes`、`expandedIndexes` | 从 0 开始的索引数组，默认均为空。分别记录选中和展开状态，支持初始化赋值。离屏卸载条目不清空状态，列表缩短时剔除越界索引。 |
| `valid`、`selectable` | 只读，表示列表配置合法、是否处于单选或多选。 |
| `activated(index)` | 主操作触发；选择、展开状态在发出信号前更新。 |
| `actionTriggered(index, actionIndex)` | 多操作列表的独立尾部操作，两个索引均从 0 开始，不同时触发主操作。 |

| 模式 | 行为 |
| --- | --- |
| 单操作 `singleAction` | 点击整行执行主操作。可设置展开内容，再次激活收起，不持久选中。 |
| 多操作 `multiAction` | 主区与 1–3 个尾部图标按钮分别响应，不允许选择或展开。 |
| 单选 `singleSelect` | 整行单选，选中项显示勾选图标。再次激活同一项仍选中。 |
| 多选 `multiSelect` | 整行切换，尾部 [CheckBox](CheckBox.md) 反映同一份状态，不是独立操作。 |
| 只读 `readOnly` | 可滚动浏览，不激活、不选择、不参与键盘焦点循环。 |

## 输入、无障碍和边界

- 指针或触摸点击操作区，拖动视口滚动。Tab 进入时优先定位首个已选索引，否则从首项开始；跳过无效、禁用和拖动项。上下或左右方向键在操作间首尾循环，Space、Enter 或 Return 激活，Tab / Shift+Tab 离开。`currentIndex` 代表当前行，不等于选择状态。
- 容器为 `Accessible.List`，应由应用设置有意义的 `Accessible.name`。行内角色、动画与颜色见[列表项](ListItem.md)。未用真实读屏软件验证播报。
- 应用赋值时使用不重复的有效索引，单选最多一项；请整体替换数组。索引不是业务 ID，插入、删除、重排或替换模型时由应用按业务 ID 更新索引。异步模型应在数据到达后设置选择。自定义委托内需要持久化的业务值应放在模型中。
- 项目不内置拖动重排；官网注明滑动揭示操作仅适用于 Android Views，本 Qt 版本不提供该手势。列表与详情页的断点布局由应用决定。

Gallery 的“列表”页可在同一组内容上切换样式和五种模式，试用展开、分隔线、禁用、拖动状态、RTL 与 200 项长列表。
