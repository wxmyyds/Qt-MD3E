# ProgressIndicator 进度指示器

[组件总览](../components.md) · [源码](../../src/components/ProgressIndicator/ProgressIndicator.qml) · [主题令牌](../../src/theme/Appearance.qml) · [Gallery 示例](../../tools/gallery/ProgressIndicatorExample.qml)

官方依据（M3 Expressive）：[概览](https://m3.material.io/components/progress-indicators/overview) · [使用指南](https://m3.material.io/components/progress-indicators/guidelines) · [规格与令牌](https://m3.material.io/components/progress-indicators/specs) · [无障碍](https://m3.material.io/components/progress-indicators/accessibility)

`M.ProgressIndicator` 实时展示持续操作的进度或不确定等待状态（适合超过 5 s 的过程，或需要在获取进度后从不确定平滑切换为确定进度的过程；200 ms–5 s 的纯不确定短时等待优先使用 [LoadingIndicator](LoadingIndicator.md)）。单一组件同时提供线性（`linear`）和圆形（`circular`）两种变体，以及平直（Flat）与波浪（Wavy）两种活动条形状。

## 示例

```qml
import QtQuick
import QtQuick.Layouts
import MD3E.Components as M

ColumnLayout {
    width: 280
    spacing: 20

    M.ProgressIndicator {
        Layout.fillWidth: true
        wavy: true
        progress: 0.65
        Accessible.name: "正在下载离线地图"
    }

    M.ProgressIndicator {
        variant: "circular"
        wavy: true
        progress: NaN
        Accessible.name: "正在加载剧集列表"
    }
}
```

## 公开接口

| 属性 | 默认值与行为 |
| --- | --- |
| `variant: string` | 默认 `"linear"`，可选 `"circular"`。其他值视为无效配置。 |
| `wavy: bool` | 默认 `false`（平直形状 Flat）。设为 `true` 启用 M3 Expressive 波浪形状（Wavy），仅活动指示条呈波浪推进，背景轨道保持平直。 |
| `progress: real` | 默认 `0`（确定模式 Determinate，按 `[0, 1]` 夹取）。设为 `NaN` 进入不确定模式（Indeterminate）；从 `NaN` 赋值为有限数值时自动执行平滑收尾过渡动效。`±Infinity` 视为无效输入。 |
| `running: bool` | 默认 `true`。在不确定模式下控制动画运行与显示；设为 `false` 时停止并隐藏。 |
| `showDelay: int` | 默认 `0`（单位 ms）。不确定模式启动前等待的非负整数毫秒数，避免瞬时任务闪烁。 |
| `trackVisible: bool` | 默认 `true`。控制背景轨道显隐；将圆形指示器放入小尺寸按钮时，按规范应设为 `false` 并将 `color` 设为按钮文字或图标色。 |
| `stopIndicatorVisible: bool` | 默认 `true`。在线性确定模式下控制轨道末端的停止圆点显隐；仅当轨道与周围表面满足至少 3:1 视觉对比度时才可关闭。 |
| `strokeWidth`、`trackThickness` | 默认均为 4 dp，可按场景调大（例如 8 dp 加粗示例），容器高度或直径自动适配。 |
| `gapSize`、`stopIndicatorSize` | 默认均为 4 dp，分别控制活动条与轨道之间的留白间隙，以及线性确定模式末端停止圆点直径。 |
| `waveAmplitude`、`wavelength`、`waveSpeed` | 波浪振幅（线性默认 3 dp、圆形默认 1.6 dp）、波长（线性确定 40 dp / 不确定 20 dp、圆形 15 dp）与每秒推进速度（默认等于波长，即 1 波长/秒）。 |
| `color`、`trackColor`、`stopIndicatorColor` | 默认映射 `Theme.colors.primary`、`Theme.colors.secondaryContainer` 与 `color`，支持按实例覆盖。 |
| `determinate`、`clampedProgress`、`valid`、`active` | 只读。分别表示是否为确定模式、夹取后的 `[0, 1]` 进度、参数是否合法及当前是否处于显示状态。 |

## 尺寸、配色与视觉细节

- **尺寸与自适应比例**：
  - **线性（Linear）**：默认隐式宽度 240 dp（实际布局通常 `Layout.fillWidth: true`，容器宽度不应小于 `minimumLinearWidth` 40 dp，贴靠屏幕边缘时建议保留 `linearEdgeInset` 4 dp 内缩），隐式高度随线宽与振幅自动计算为 `maxStroke + (wavy ? 2 * waveAmplitude : 0)`（4 dp 平直为 4 dp、波浪为 10 dp；8 dp 平直为 8 dp、波浪为 14 dp）。
  - **圆形（Circular）**：平直基准中心直径 `circularBaseDiameter` 36 dp、波浪基准中心直径 `circularWavyBaseDiameter` 40.8 dp，完全对齐官方规格图尺寸（4 dp 平直为 40×40 dp、4 dp 波浪为 48×48 dp、8 dp 平直为 48×48 dp、8 dp 波浪为 52×52 dp 且波长自动匹配至 24 dp 避免厚线波谷折角）。显式缩放组件 `width`、`height`（推荐范围 24–240 dp）时，线宽、间隙、振幅和波长同步等比缩放，圆周波数取整闭合以确保首尾无缝衔接。
- **0% 空轨、起点圆点与末端停止点**：确定进度在精确 0% 时仅显示背景轨道（及线性末端停止点），不绘制重叠圆点；一旦进度大于 0%，活动条立即在线性起点或圆形 12 点钟位置显示为一个圆点，并与轨道保持标准 4 dp 净间隙。线性确定模式的末端停止圆点在活动条逼近终点时平滑缩小直至融合。
- **配色与无阴影**：统一采用合并后的 `md.comp.progress-indicator.*` 令牌（原拆分的四色及 `surface-container-highest` 旧令牌集与固定 `thick` 变体令牌均已被官方废弃）。组件无标高投影、无状态层、无涟漪和焦点环，不拦截指针事件，也不进入 Tab 键盘焦点链。
- **RTL 镜像**：线性变体在 `LayoutMirroring.enabled` 下水平镜像（从右向左填充推进，停止点位于左端）；圆形变体按官方规范保持 12 点钟顺时针方向，不作镜像。

## 动效与过渡

- **确定波浪振幅收放**：当 `wavy: true` 处于确定模式时，进度 `≤ 10%` 或 `≥ 95%` 目标振幅自动归零，中间区间展开至满振幅，切换时以 500 ms 缓动平滑收放。
- **不确定循环**：线性不确定模式以 1750 ms 为周期交替伸缩推进两段活动条；圆形不确定模式以 6000 ms 为周期在 10%–87% 弧长间伸缩（前 3000 ms 线性展开，后 3000 ms 按标准缓动收起），同时叠加连续顺时针旋转与每 1500 ms 一次的 90° 强调减速步进。
- **不确定→确定平滑过渡**：当运行中的不确定指示器收到有限 `progress` 值时，线性变体先加速跑完当前周期残段再平滑填充至目标进度，圆形变体将当前弧长与旋转角平滑收拢回 12 点钟起点并对齐目标进度。

## 无障碍与已确认取舍

- **无障碍语义**：设置 `Accessible.role: Accessible.ProgressBar`，未激活时自动设置 `Accessible.ignored: true`；确定模式只读暴露 `value`（0–100）、`minimumValue` 和 `maximumValue`。调用方应设置描述具体过程与对象的 `Accessible.name`（例如“正在加载新闻文章”）。
- **已确认的设计取舍**：
  1. 公开接口合并为单一 `M.ProgressIndicator`，通过 `variant: "linear" | "circular"` 与 `wavy: bool` 组合控制。
  2. 圆形不确定模式在平直与波浪形状下默认统一显示 `secondaryContainer` 背景轨道，与官网概览和指南图示一致；嵌入小按钮时通过 `trackVisible: false` 显式移除轨道。
  3. 粗细与波浪参数直接暴露数值属性并自动适配容器尺寸，不引入官方已废弃的 `thick` 枚举。
  4. 尚未使用真实读屏软件验证播报。

## Gallery 预览

Gallery 的「进度指示器」页支持切换线性/圆形变体、平直/波浪形状、圆形三档缩放尺寸、0%–100% 确定进度与不确定模式、8 dp 加粗线宽示例、轨道与末端停止点显隐、运行启停、200 ms 延迟显示、RTL 布局，并提供「从不确定平滑过渡到确定进度」与「按钮内无轨道圆形加载」两个真实场景演示。
