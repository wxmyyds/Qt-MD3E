# Button 按钮

依据 Material Design 3 Expressive 的 [概览](https://m3.material.io/components/buttons/overview)、[使用指南](https://m3.material.io/components/buttons/guidelines)、[规格与令牌](https://m3.material.io/components/buttons/specs) 和 [无障碍说明](https://m3.material.io/components/buttons/accessibility)。实现位于 `src/components/Button/Button.qml`，基于 Qt 6.8+ 的 `QtQuick.Templates.Button`。

## 内容与接口

```qml
import MD3E.Components

Button {
    text: checked ? "已收藏" : "收藏"
    iconName: "favorite"
    variant: "tonal"
    shape: "round"
    checkable: true
}
```

- `text` 必填，使用简短的单行纯文本。五种样式均可通过 `iconName` 添加前置 Material Symbols 图标，默认无图标。仅图标操作使用 [IconButton](IconButton.md)，不再提供内容模式开关。
- `variant` 只选择配色，默认 `filled`。`checkable` 默认为 `false`，普通按钮以 `clicked` 执行动作；切换按钮用 Qt 的 `checked` 保存状态，用户切换发出 `toggled`，无需在 `onClicked` 中再次取反。`selected` 是 `checkable && checked` 的只读结果。`text` 样式不支持切换。
- `shape` 默认为 `round`，也可选 `square`。切换按钮选中后两种轮廓互换，图标由线框变为填充。按下时两种轮廓都采用对应档位的按下圆角，释放或取消后恢复当前选择对应的轮廓。
- `size` 默认 `small`。`fontSize`、`iconSize` 为正值时覆盖相应字号或图标尺寸。内容按实际宽度测量，加宽时整组居中。启用 Qt 布局镜像并向子项传递时，前置图标位于右侧。
- `valid` 为只读校验结果。空白、多行标签、未知样式、形状或尺寸、可切换的 `text` 均为无效配置，默认不显示，不替换成别的样式。作为 Qt 视图委托时请显式声明所需的 `required property`（如 `modelData`）。

作为 [ButtonGroup](ButtonGroup.md) 的直接子项时，组统一管理尺寸、形状与布局；连接组的左右圆角可不同。`text` 样式只适用于独立模式下的普通按钮。

## 尺寸与布局

默认数值为 Qt 逻辑像素。`Appearance.button.sizes` 提供五档默认值；全局自定义时替换完整的尺寸表，保留各档位及字段。`font` 指向 `Typography` 样式，跟随 `Fonts.ui`。

| `size` | 容器高 | 单侧内边距 | 图标 / 间距 | 方形 / 按下圆角 | 描边 | 排版 |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| `extraSmall` | 32 | 12 | 20 / 4 | 12 / 8 | 1 | `labelLarge` |
| `small` | 40 | 16 | 20 / 8 | 12 / 8 | 1 | `labelLarge` |
| `medium` | 56 | 24 | 24 / 8 | 16 / 12 | 1 | `titleMedium` |
| `large` | 96 | 48 | 32 / 12 | 28 / 16 | 2 | `headlineSmall` |
| `extraLarge` | 136 | 64 | 40 / 16 | 28 / 16 | 3 | `headlineLarge` |

圆形轮廓的半径为容器高度的一半。`containerHeight` 允许随过大的内容增高。隐式尺寸和布局最小尺寸保证至少 48 × 48 的交互区域（`Appearance.button.minimumTarget`）；XS 和 S 的视觉容器在其中垂直居中，透明边缘也可点击。布局应预留焦点环空间，避免强制缩小控件或裁切过长的标签。

## 颜色与交互反馈

以下各格为 `Theme.colors` 的容器 / 内容角色，内容包括图标和文字。

| `variant` | 普通 | 切换未选中 | 切换已选中 |
| --- | --- | --- | --- |
| `elevated` | `surfaceContainerLow` / `primary` | 同普通 | `primary` / `onPrimary` |
| `filled` | `primary` / `onPrimary` | `surfaceContainer` / `onSurfaceVariant` | `primary` / `onPrimary` |
| `tonal` | `secondaryContainer` / `onSecondaryContainer` | 同普通 | `secondary` / `onSecondary` |
| `outlined` | 透明 / `onSurfaceVariant` | 同普通 | `inverseSurface` / `inverseOnSurface`，无描边 |
| `text` | 透明 / `primary` | 不支持 | 不支持 |

- `containerColor`、`contentColor`、`outlineColor` 可覆盖启用态，默认描边为 `outlineVariant`。`stateLayerColor`、`rippleColor` 默认跟随实际 `contentColor`，也可独立覆盖。`shadowColor` 默认 `shadow`。`elevation` 可覆盖标高（逻辑像素）。`elevated` 静止、聚焦和按下为 1，悬停升至 3；`filled` 和 `tonal` 仅悬停时为 1；其余为 0。数值来自 `Appearance.button.restingElevation` 和 `hoveredElevation`，分别对应系统层级 1、2。
- 禁用时不响应输入，无阴影、状态层、焦点环和涟漪。内容为 `onSurface` 38%，普通或未选中的 `outlined` 保留透明底和 `outlineVariant` 描边，其余容器为 `onSurface` 10%。百分比分别来自 `Appearance.button.disabledContentOpacity`、`disabledContainerOpacity`。
- 悬停状态层 8%，键盘焦点状态层 10%。按下由 10% 的有界涟漪单独表达，不叠加状态层。鼠标和触控从按下位置扩散，透明边缘映射至容器边界。拖出后在控件外释放取消操作。
- Tab / Shift+Tab 移动焦点，空格使用 Qt 原生按钮行为，Return 和数字键盘 Enter 调用 Qt `click()`，忽略 Enter 的自动重复。控件或祖先隐藏时释放焦点，取消未完成的按压。无效配置即使显式显示也禁用输入，恢复有效后继续使用调用方的 `enabled` 绑定。键盘激活从中心扩散。外焦点环 `focusIndicatorColor` 默认 `secondary`。辅助技术读取按钮名称 `text`、可切换性和选中状态，装饰图标与内部文本不单独朗读。

## 项目选择与限制

- Qt 实现使用 `Appearance.animation.expressiveFastSpatial` 的 350 ms 贝塞尔近似，不是物理弹簧模拟；容器颜色过渡为 200 ms。涟漪淡入、扩散、淡出分别为 75、225、150 ms。焦点环宽度 / 外间距默认取 3 / 2（`Appearance.button.focusThickness`、`focusOffset`）。这些实现参数不作为官网精确数值承诺。
- 阴影由内部 `SurfaceShadow` 使用 Qt Canvas 绘制，随按钮圆角变化，实际模糊效果受渲染后端影响。图标需要系统安装 Material Symbols Rounded；没有内置替代图形。
- Gallery 的 Button 页可点击样式和尺寸样例，右侧控制切换模式、形状、前置图标和当前预览的启用状态。禁用预览不影响样例；选中 `text` 会退出切换模式并清除选择。
