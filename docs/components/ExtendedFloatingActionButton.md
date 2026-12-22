# ExtendedFloatingActionButton 扩展悬浮操作按钮

[返回组件总览](../components.md) · [ExtendedFloatingActionButton.qml](../../src/components/ExtendedFloatingActionButton/ExtendedFloatingActionButton.qml)

图标不足以解释主操作时，用扩展悬浮操作按钮（Extended FAB）显示简短文字。图标可选；只需要图标时用 [FloatingActionButton](FloatingActionButton.md)。

官方依据（Material Design 3 Expressive）：[概览](https://m3.material.io/components/extended-fab/overview) · [使用指南](https://m3.material.io/components/extended-fab/guidelines) · [规格与令牌](https://m3.material.io/components/extended-fab/specs) · [无障碍](https://m3.material.io/components/extended-fab/accessibility)

## 用法

```qml
import QtQuick
import MD3E.Components as M

Item {
    id: page
    property bool compactActions: false
    signal createDocument()

    M.ExtendedFloatingActionButton {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 16
        text: "新建文档"
        iconName: "add"
        expanded: !page.compactActions
        onClicked: page.createDocument()
    }
}
```

宿主将按钮放在滚动区域外，预留边距和焦点环空间，可在向下滚动时设置 `compactActions`，向上滚动时取消。组件不监听特定滚动视图，不自动改变位置，也不会在点击时切换展开状态。省略 `iconName` 即为纯文字按钮。

## 公开接口

| 属性或信号 | 默认值与行为 |
| --- | --- |
| `text` | 必填，非空单行文字。同时提供按钮无障碍名称和收起后的提示。 |
| `iconName` | 默认 `""`。可指定 Material Symbols Rounded 字形名称，图标依赖系统字体。 |
| `expanded` | 默认 `true`。有图标时设为 `false` 收起；纯文字始终展开，不改写宿主绑定。 |
| `embedded` | 默认 `false`。用于[导航轨](NavigationRail.md)内的主操作，设为 `true` 后所有状态均不绘制投影，其他输入反馈不变。 |
| `hasIcon`、`effectiveExpanded` | 只读，表示是否有图标和实际目标展开状态。 |
| `size`、`variant` | 默认 `medium`、`primaryContainer`。非法尺寸、配色或文字使 `valid` 为假，按钮隐藏并禁用输入。 |
| `fontSize`、`iconSize` | 默认 `-1`，正数覆盖字号、图标尺寸。覆盖时请确保内容放得下。 |
| `containerColor`、`contentColor` | 默认使用下表角色，图标与文字共用内容色。 |
| `stateLayerColor`、`rippleColor`、`focusIndicatorColor`、`shadowColor` | 默认分别跟随内容色、内容色、`secondary` 和 `shadow`，可以独立覆盖。 |
| `valid`、`sizeToken`、`effectiveFontSize`、`effectiveIconSize`、`effectiveRadius`、`fabElevation` | 只读配置与视觉状态。 |
| `clicked()` | 鼠标、触摸点按或键盘激活时执行一次主操作，不用于切换选中状态。 |

## 尺寸与布局

尺寸单位为 Qt 逻辑像素。宽度随单行文字、图标、间距和内边距变化；没有图标时不留图标位或图文间距。图标位于起始侧，RTL 时在右。收起后为等高正方形，图标居中。`small` 对应普通 FAB 的 `fab`，不是已弃用的普通 Small FAB。

| `size` | 高度 | 图标 | 圆角 | 每侧内边距 | 图文间距 | 文字样式 |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| `small` | 56 | 24 | 16 | 16 | 8 | `Typography.titleMedium` |
| `medium`（默认） | 80 | 28 | 20 | 26 | 12 | `Typography.titleLarge` |
| `large` | 96 | 36 | 28 | 28 | 16 | `Typography.headlineSmall` |

尺寸令牌位于 `Appearance.fab.extendedSizes`，高度、图标和圆角取自对应的 `Appearance.fab.sizes`。建议使用隐式宽度。

## 配色与状态

| `variant`（容器） | 文字与图标 |
| --- | --- |
| `primaryContainer` | `onPrimaryContainer` |
| `secondaryContainer` | `onSecondaryContainer` |
| `tertiaryContainer` | `onTertiaryContainer` |
| `primary` | `onPrimary` |
| `secondary` | `onSecondary` |
| `tertiary` | `onTertiary` |

浅色和深色主题跟随 `Theme.colors`。与普通 FAB 共用阴影及状态优先级，默认、聚焦、按下标高为 6，仅悬停时为 8。悬停和聚焦分别显示 8%、10% 状态层，按下仅显示 10% 有界涟漪，键盘聚焦显示外侧焦点环（宽 3、外间距 2）。禁用时标高为 0，容器和内容使用 `onSurface` 的 10% 和 38% 不透明度，不接受输入。

收展使用同一个按钮，宽度与图标位置采用 `expressiveFastSpatial`（350 ms），文字裁剪并用 `expressiveEffects`（200 ms）淡入淡出。可在动画途中反转，不重建按钮，不改变焦点。无需启用可选 `MD3E.Animation` 模块。

## 交互与无障碍

图标和文字共用一个 `Accessible.Button`，装饰内容不单独朗读。Tab 聚焦，空格、Return 或数字键盘 Enter 激活。展开时不重复提示；收起后悬停、键盘聚焦或长按使用 [Plain Tooltip](Tooltip.md)，重新展开时立即关闭提示。

## Gallery 与限制

在 Gallery 中点击预览下方的收展按钮，或在属性面板切换图标、RTL、三档尺寸、六种配色及启用状态。页面显示当前标高和激活次数。普通 FAB 和 Extended FAB 的预览设置分别保存。

宿主应为展开后的完整标签留出空间。固定 `width` 或同时锚定左右两侧会阻止按钮随内容改变宽度，过窄时文字可能被裁剪。只支持单行纯文本。
