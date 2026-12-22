# LoadingIndicator 加载指示器

[组件总览](../components.md) · [源码](../../src/components/LoadingIndicator/LoadingIndicator.qml) · [主题令牌](../../src/theme/Appearance.qml) · [Gallery 示例](../../tools/gallery/LoadingIndicatorExample.qml)

官方依据（M3 Expressive）：[概览](https://m3.material.io/components/loading-indicator/overview) · [使用指南](https://m3.material.io/components/loading-indicator/guidelines) · [规格与令牌](https://m3.material.io/components/loading-indicator/specs) · [无障碍](https://m3.material.io/components/loading-indicator/accessibility) · [形状形变](https://m3.material.io/styles/shape/shape-morph)

`M.LoadingIndicator` 通过连续形状形变和旋转表达正在进行的短时操作（通常为 200 ms 至 5 s），在 M3 Expressive 中取代绝大多数不确定圆形进度条。支持默认无容器（Default）和带圆形背景容器（Contained）两种官方配置，也支持外部 0..1 进度驱动形变旋转。

## 示例

```qml
import QtQuick
import QtQuick.Layouts
import MD3E.Components as M

RowLayout {
    spacing: 24

    M.LoadingIndicator {
        Accessible.name: "正在加载文章"
    }

    M.LoadingIndicator {
        contained: true
        showDelay: 200
        Accessible.name: "正在刷新列表"
    }

    M.LoadingIndicator {
        contained: true
        progress: 0.65
        Accessible.name: "下拉刷新进度"
    }
}
```

## 公开接口

| 属性 | 默认值与行为 |
| --- | --- |
| `contained: bool` | 默认 `false`（Default 配置，仅绘制活动形状）。设为 `true`（Contained 配置）时在后方绘制正圆容器，适合叠放在内容上方或配合刷新场景增强对比。 |
| `running: bool` | 默认 `true`。在不确定循环加载模式下控制指示器运行与显示；设为 `false` 时停止动画并隐藏绘制。 |
| `progress: real` | 默认 `NaN`（不确定循环加载）。赋值为有限实数时进入进度驱动模式，按 `[0, 1]` 夹取驱动形状形变与逆时针旋转；`±Infinity` 视为无效输入。 |
| `showDelay: int` | 默认 `0`（单位 ms）。非负整数；在不确定循环加载启动时等待该时长再显示，避免低于 200 ms 的瞬时任务造成界面闪烁。若在等待期间停止，不会闪出。 |
| `indicatorColor`、`containerColor` | 活动形状色与容器色，默认跟随 `contained` 和明暗主题自动映射，允许按实例覆盖。 |
| `determinate`、`clampedProgress` | 只读。分别表示当前是否处于进度驱动模式，以及夹取到 `[0, 1]` 后的进度值。 |
| `valid`、`active` | 只读。分别表示属性配置合法、当前正在显示指示器（配置合法且未处于停止或延迟等待期）。 |

## 尺寸、配色与视觉状态

- **尺寸与比例**：[Appearance.loadingIndicator](../../src/theme/Appearance.qml) 定义默认容器尺寸 `containerSize` 为 48 dp，内部活动形状基准尺寸 `indicatorSize` 为 38 dp（确保旋转与弹性形变时不裁切），推荐缩放范围 `minimumSize` 24 dp 至 `maximumSize` 240 dp。修改组件 `width`、`height` 时，内部绘制区居中保持 1:1 正方形，容器与活动形状维持 48:38 的恒定比例。
- **配色角色**：Default 配置的活动形状使用 `Theme.colors.primary`；Contained 配置的活动形状切换为 `Theme.colors.onPrimaryContainer`，圆形容器使用 `Theme.colors.primaryContainer`（圆角 `full`）。Specs 页面另有一条已标记废弃的旧令牌 `md.comp.loading-indicator.container.color`（映射 `secondary-container`）及部分旧图注残留文字，官方已在令牌说明中明确由 `contained.*` 取代，本实现采用现行生效令牌。
- **标高与投影**：官方令牌与规格图均无标高和阴影定义。两种配置在静止和运行中均不绘制投影，也不使用状态层、涟漪、焦点环或禁用态（任务未运行时直接隐藏）。不拦截鼠标或触摸事件，不参与 Tab 键盘焦点链。

## 动效与形状序列

- **不确定循环（Indeterminate）**：活动形状按官方 7 个 Material 3 形状依次首尾循环形变：`SoftBurst` → `Cookie9Sided` → `Pentagon` → `Pill` → `Sunny` → `Cookie4Sided` → `Oval`。每段间隔 `morphInterval` 650 ms，采用欠阻尼弹簧（刚度 200、阻尼比 0.6）推进形变并叠加每步 90° 顺时针步进旋转与周期 `rotationDuration` 4666 ms 的连续顺时针全局旋转。
- **进度驱动（Determinate）**：随 `clampedProgress` 从 `0` 到 `1`，形状在 `Circle`（预旋转 18° 以平顺衔接波峰）与 `SoftBurst` 之间插值形变，并同步逆时针旋转 `0°` 至 `180°`。
- **渲染抗锯齿**：内部基于三次贝塞尔曲线插值并在 `Canvas` 开启独立抗锯齿，在软件渲染与 OpenGL RHI（单采样交换链）下均保持旋转边缘平滑，不依赖全局 MSAA，也不依赖可选的 `MD3E.Animation` 模块。

## 无障碍与规范取舍

- **无障碍语义**：组件设置 `Accessible.role: Accessible.ProgressBar`，未激活时自动设置 `Accessible.ignored: true`；进度驱动模式只读暴露 `value`（0–100）、`minimumValue` 和 `maximumValue`。由于组件本身不含可见文字，调用方应根据具体任务设置清晰的 `Accessible.name`（例如“正在加载文章”或“正在刷新页面”）。嵌入按钮等自定义背景时，应确保活动形状与背景具备至少 3:1 的视觉对比度。
- **已确认的范围与取舍**：
  1. 官网 Guidelines 指出超过 5 s 的长耗时任务或需要从不确定过渡到确定剩余进度的场景应使用 `Progress indicators`；本组件提供的 `progress` 属性用于外部拉拽阈值或短时进度驱动形变，不应与进度条混用过渡。
  2. 官网注明下拉刷新（Pull-to-refresh）手势属于 Android Compose 容器特性，且无障碍要求必须同时提供按钮或菜单等单指针刷新入口。本库仅实现 `M.LoadingIndicator` 指示器本身及可选 `showDelay`，不顺带内置移动端专属的下拉刷新手势容器。
  3. 尚未使用真实读屏软件验证播报。

## Gallery 预览

Gallery 的「加载指示器」页支持切换默认与带容器配置、四档尺寸（24 / 48 / 96 / 144 dp）、不确定循环与 0%–100% 进度驱动、运行启停、200 ms 延迟显示、按钮旁短时任务防闪烁演示及 RTL 布局。
