# LoadingIndicator 加载指示器

[组件总览](../components.md) · 官方 [Overview](https://m3.material.io/components/loading-indicator/overview) · [Guidelines](https://m3.material.io/components/loading-indicator/guidelines) · [Specs](https://m3.material.io/components/loading-indicator/specs) · [Accessibility](https://m3.material.io/components/loading-indicator/accessibility) · [形状形变](https://m3.material.io/styles/shape/shape-morph) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

M3 Expressive 的加载指示器用于短时、不确定等待和形状形变。持续时间较长或需要明确进度时应使用 [ProgressIndicator](ProgressIndicator.md)。

![默认、确定和带容器的加载指示器](../screenshots/LoadingIndicator/Variants.png)

## LoadingIndicator 与 ContainedLoadingIndicator

```qml
import QtQuick
import MD3E.Components as M

Row {
    spacing: 16
    M.LoadingIndicator {}

    M.LoadingIndicator { progress: 0.65 }

    M.ContainedLoadingIndicator {}

    M.ContainedLoadingIndicator {
        progress: 0.65
        containerShape: 24
    }
}
```

`LoadingIndicator` 是无容器公开变体，`ContainedLoadingIndicator` 是带容器公开变体。两者的共同接口如下：

| 属性 | 默认值与说明 |
| --- | --- |
| `progress` | `NaN` 表示不确定循环；有限值进入确定形变并夹取到 0–1。 |
| `indicatorColor` / `color` | 活动形状颜色；`LoadingIndicator.color` 对应 Compose 的 `color`，与 `indicatorColor` 读写同一颜色，无容器默认 `primary`，带容器默认 `onPrimaryContainer`。 |
| `containerColor` | 带容器背景，默认 `primaryContainer`。无容器不绘制。 |
| `containerShape` | 带容器形状半径，默认 `full`；可覆盖为项目形状值。 |
| `polygons` | `var`，默认 `null`。当前绘制使用内置形状序列，设置此属性不会替换形状。 |
| `determinate`、`clampedProgress`、`valid` | 只读状态；`value` 为 0–100，`minimumValue` 为 0，`maximumValue` 为 100。 |

`LoadingIndicatorDefaults` 提供 `containerWidth/Height`（48dp）、`indicatorSize`（38dp）、默认颜色和全圆形状。Qt 用 `progress: NaN` 表达 Compose 的无参数不确定重载，这是 QML 无函数重载时的类型适配。

## 尺寸、动效与反馈

容器默认 48×48dp，活动形状基准 38dp。默认形状序列为 SoftBurst、Cookie9Sided、Pentagon、Pill、Sunny、Cookie4Sided、Oval；确定模式在 Circle 与 SoftBurst 间形变并随进度逆时针旋转。不确定模式每 650ms 进入下一形状，叠加 90° 步进和 4666ms 全局旋转，使用弹簧形变。组件无状态层、涟漪、阴影和焦点环，也不拦截指针事件。

`ContainedLoadingIndicator` 的容器为主题 `primaryContainer`，活动形状为 `onPrimaryContainer`；`LoadingIndicator` 的活动形状为 `primary`。颜色和尺寸都可按实例覆盖，形状在高 DPI 和软件渲染下保持抗锯齿。

两种变体共享 [只读三次贝塞尔控制点](../../src/components/LoadingIndicator/LoadingShapes.cpp)。[原生绘制层](../../src/components/LoadingIndicator/LoadingIndicatorBase.cpp) 使用 `QPainterPath` 逐段插值，每个实例独立维护进度、旋转角度和当前帧；切换一个实例的进度模式不会重置其他实例。

## 无障碍与限制

组件设置 `Accessible.ProgressBar`。确定模式使用 0–100 的只读数值；调用方应设置描述任务的 `Accessible.name`，例如“正在同步照片”。指示器本身不提供取消、重试、下拉刷新或超时策略。

依据 [Compose Material 3 1.5.0 源码](https://dl.google.com/dl/android/maven2/androidx/compose/material3/material3/1.5.0/material3-1.5.0-sources.jar) 中的 `LoadingIndicator.kt`（`ExperimentalMaterial3ExpressiveApi`）和 [LoadingIndicatorDefaults](https://developer.android.com/reference/kotlin/androidx/compose/material3/LoadingIndicatorDefaults)，两种变体都支持确定和不确定模式。Compose 的 `polygons` 接受至少两个 `RoundedPolygon`；Qt 版目前只绘制预计算的默认形状，不支持自定义多边形序列。

源码：[LoadingIndicator](../../src/components/LoadingIndicator/LoadingIndicator.h) · [实现](../../src/components/LoadingIndicator/LoadingIndicator.cpp) · [ContainedLoadingIndicator](../../src/components/ContainedLoadingIndicator/ContainedLoadingIndicator.h) · [实现](../../src/components/ContainedLoadingIndicator/ContainedLoadingIndicator.cpp) · [LoadingIndicatorDefaults](../../src/components/LoadingIndicatorDefaults/LoadingIndicatorDefaults.h) · [实现](../../src/components/LoadingIndicatorDefaults/LoadingIndicatorDefaults.cpp)
