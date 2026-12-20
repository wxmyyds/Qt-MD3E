# ButtonGroup 按钮组

依据 Material Design 3 Expressive 的 [概览](https://m3.material.io/components/button-groups/overview)、[使用指南](https://m3.material.io/components/button-groups/guidelines)、[规格与令牌](https://m3.material.io/components/button-groups/specs) 和 [无障碍说明](https://m3.material.io/components/button-groups/accessibility)。实现位于 `src/components/ButtonGroup/ButtonGroup.qml`。

```qml
import MD3E.Components as M

M.ButtonGroup {
    variant: "connected"
    selectionRequired: true

    M.Button { text: "日"; variant: "tonal" }
    M.Button { text: "周"; variant: "tonal"; checked: true }
    M.IconButton { text: "收藏"; iconName: "favorite"; variant: "tonal" }
}
```

使用模块别名可与 Qt Quick Controls 的同名类型区分。直接放入 [Button](Button.md) 和 [IconButton](IconButton.md)，不要用额外容器包住按钮。组管理位置、宽度、尺寸和外形；子项负责文字、图标、配色、可用性和 `clicked` 等信号。不要同时给子项设置定位锚点、替换背景或启用另一套互斥逻辑。

## 接口与选择

| 属性 | 默认值 | 行为 |
| --- | --- | --- |
| `variant` | `standard` | `standard` 按内容排列；`connected` 等宽连接。 |
| `size`、`shape` | `small`、`round` | 五档尺寸；外形可改为 `square`。 |
| `selectionMode` | 随 `variant` | 标准组默认 `independent`，连接组默认 `single`；均支持 `single` 和 `multiple`。显式指定后不再随变体切换。 |
| `selectionRequired` | `false` | 单选和多选时保留至少一个选择；独立模式不干预。 |
| `mirrored` | 跟随布局镜像或应用 RTL | 反转排列、首尾圆角和左右键方向。按钮内部图文顺序由 Qt `LayoutMirroring` 及其子项继承设置控制。 |
| `buttons`、`checkedButtons` | 只读 | 按子项顺序列出直接按钮、其中有效且可切换的已选按钮。通过子项 `checked` 读写选择，不直接修改数组。 |
| `valid`、`connected`、`spacing` | 只读 | 配置是否合法、是否为连接组及当前视觉间隔。未知配置或 `connected` 配合 `independent` 无效，默认隐藏且禁用按钮输入。 |

- `independent` 保留各按钮自身的 `checkable`，可以混合普通动作与切换按钮。其他模式由组启用 `checkable`，此时 `Button` 的 `text` 配色不适用。
- 单选时，点击或程序设置新选择会取消其他选择。初始化或从多选转入单选时，若已有多项选中，保留顺序最靠前的一项。非必选时可以再次激活以清空。
- 必选时，没有选择就选中首个可见、有效且启用的按钮；没有可选项时等待可用项。取消最后一个可用选择会重新选中该项。隐藏或禁用不会主动清除已有选择；移出组后不再计入选择。子项移出组时恢复原有布局与样式绑定，保留 `checked` 值。

## 布局、形状与动效

默认值为 Qt 逻辑像素。高度沿用按钮令牌；`Appearance.buttonGroup.sizes` 控制下表的标准间隔与连接组圆角。交互区域默认至少 48 × 48，视觉容器可以更小。

| `size` | 容器高 | 标准间隔 | 连接组内侧圆角 | 连接组按下圆角 |
| --- | ---: | ---: | ---: | ---: |
| `extraSmall` | 32 | 18 | 4 | 2 |
| `small` | 40 | 12 | 8 | 4 |
| `medium` | 56 | 8 | 8 | 4 |
| `large` | 96 | 8 | 16 | 12 |
| `extraLarge` | 136 | 8 | 20 | 16 |

- **标准组**：保留独立按钮轮廓。按住时目标扩宽自身基准宽度的 15%（`Appearance.buttonGroup.expansion`），由左右邻项分担，端点只向一侧扩展。受邻项内容和最小交互区域限制，余量不足时缩小扩展量。组的总宽度不变，释放或取消后复原。
- XS 连接组的内角在官网尺寸图及文字中为 4，而 `md.comp.button-group.connected.xsmall.inner-corner.corner-size` 指向 8。采用图文一致的 4；为使按下仍有形变，按下角取 2 是项目选择。
- **连接组**：间隔为 2（`Appearance.buttonGroup.connectedSpacing`）。本项目以最宽按钮的隐式宽度为每项下限，额外空间均分。`round` 保持组的两个外端为半圆；`square` 外端采用与内侧相同的规则。其余角未选中时取内侧圆角，选中后变圆，按住时取按下圆角。宽度不随按压变化。
- 宽度联动和圆角动画使用 `Appearance.animation.expressiveFastSpatial`（默认 350 ms 贝塞尔曲线），容器颜色沿用按钮的 200 ms 过渡。焦点环、阴影、状态层和涟漪跟随实际左右圆角，无需可选的 Animation 模块。

### 连续布局的最大宽度由宿主控制

**宿主决定连续按钮组（`connected`）的最大宽度，组件不设固定上限。** [官方使用指南](https://m3.material.io/components/button-groups/guidelines)建议连续组铺满所在页面或表面，并在大窗口中考虑限制整组宽度，未规定统一的最大值。

宿主应约束整组，而不是逐个设置按钮宽度。在 Qt Quick Layouts 中，连续组默认填充可用宽度，宿主可通过 `Layout.maximumWidth` 限宽；在普通容器中，宿主可直接绑定组的 `width`。如果可用宽度小于 `implicitWidth`，按钮仍保持单行排列，由宿主提供横向滚动并为焦点环留出边距。

## 配色、输入和限制

- 组不额外绘制底色。按钮沿用各自的 `Theme.colors` 角色和颜色覆盖，例如 `tonal` 从 `secondaryContainer` / `onSecondaryContainer` 切换到选中的 `secondary` / `onSecondary`。浅色、深色均随主题切换。悬停和键盘聚焦使用状态层，鼠标或触控按下时使用有界涟漪，不叠加两种反馈。禁用项保留布局，不接受输入。
- 组不是额外的 Tab 停靠点。方向键在可见、有效且启用的按钮间循环移动焦点，不改变选择；上下键按子项顺序移动。空格、Return 和数字键盘 Enter 激活当前项。辅助技术通过各按钮的 `text`、可切换性和选中状态读取信息；没有额外的单选组播报。组内 IconButton 沿用自己的 [Plain Tooltip](Tooltip.md)，文字按钮和组容器不重复显示标签。
- Gallery 上下两行分别展示标准和连续布局，均按隐式宽度居中，各自滚动并跟随焦点。两行共享尺寸、外形、选择模式、必选、RTL 和启用设置，选中状态彼此独立。默认模式下标准组独立、连续组单选，必选仅作用于后者。
