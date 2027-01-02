# ProgressIndicator 进度指示器

[组件总览](../components.md) · 官方 [Overview](https://m3.material.io/components/progress-indicators/overview) · [Guidelines](https://m3.material.io/components/progress-indicators/guidelines) · [Specs](https://m3.material.io/components/progress-indicators/specs) · [Accessibility](https://m3.material.io/components/progress-indicators/accessibility) · [Compose API](https://developer.android.com/reference/kotlin/androidx/compose/material3/package-summary)

本组按 Compose Material 3 公开 API 拆分为四个类型，不再通过 `variant`/`wavy` 字符串切换：`LinearProgressIndicator`、`CircularProgressIndicator`、`LinearWavyProgressIndicator` 和 `CircularWavyProgressIndicator`。

![四种进度指示器](../screenshots/ProgressIndicator/Variants.png)

## 四个公开组件

```qml
import QtQuick
import MD3E.Components as M

Column {
    spacing: 16
    M.LinearProgressIndicator {
        width: 240
        progress: 0.65
    }
    M.CircularProgressIndicator { progress: 0.65 }
    M.LinearWavyProgressIndicator { width: 240; progress: 0.65 }
    M.CircularWavyProgressIndicator { progress: 0.65 }
}
```

共同属性：

| 属性 | 说明 |
| --- | --- |
| `progress` | 有限值为确定模式并夹取到 0–1；`NaN` 为不确定模式。默认 `NaN`，与 Compose 的无参数不确定重载一致。 |
| `color`、`trackColor` | 活动条与轨道颜色。平直圆形不确定模式的默认轨道为透明；波浪圆形不确定模式使用波浪默认轨道色。 |
| `strokeWidth`、`trackStrokeWidth` | 活动条和轨道线宽，默认 4dp。 |
| `strokeCap` | `ProgressIndicatorDefaults.Round` 或 `ProgressIndicatorDefaults.Butt`。 |
| `gapSize` | 活动条和轨道之间的间隙，默认 4dp。 |
| `drawStopIndicator`、`stopSize` | 线性确定模式末端停止指示器及直径，默认绘制 4dp。 |
| `determinate`、`clampedProgress`、`valid` | 只读状态；`value` 为 0–1，`minimumValue` 为 0，`maximumValue` 为 1。 |

波浪类型还公开 `amplitude`、`wavelength` 和 `waveSpeed`。`amplitude` 是 0–1 的归一化值，确定模式也可传函数接收当前进度并返回归一化值；不要把它当作像素高度。默认波长为线性确定 40dp、线性不确定 20dp、圆形 15dp，`waveSpeed` 默认等于波长。

## 默认值与尺寸

`ProgressIndicatorDefaults` 提供 `linearColor`、`circularColor`、线性/圆形轨道色、4dp 的圆形线宽、Round/Butt 枚举、间隙、停止点和进度动画默认值。`WavyProgressIndicatorDefaults` 提供波浪颜色、线宽、波长、容器尺寸和 `indicatorAmplitude` 函数。

线性平直默认宽 240dp、高 4dp；线性波浪默认高约 10dp。圆形平直默认约 40×40dp，圆形波浪默认约 48×48dp；显式设置 `width`/`height` 时，组件按可用正方形和线宽重新计算绘制几何。组件不绘制标高、状态层或涟漪，也不进入 Tab 焦点链。

## 动效与无障碍

确定进度使用平滑数值动画；波浪振幅在进度接近两端时按官方归一化规则收缩。不确定线性动画周期约 1750ms，圆形约 6000ms，波浪振幅使用主题的标准/强调缓动。组件设置 `Accessible.ProgressBar`，调用方应给出任务名称；确定模式可读取 0–1 的数值范围。真实读屏软件和 GPU 设备上的动画中间帧尚未验证。

Qt 适配保留了 QML 的 `progress: NaN` 约定，并把 Compose 的 `StrokeCap` 映射为 `ProgressIndicatorDefaults` 枚举。组件拆分、默认不确定状态、平直圆形不确定透明轨道和归一化 `amplitude` 均按 AndroidX 公开 API 处理。

源码：[LinearProgressIndicator](../../src/components/LinearProgressIndicator/LinearProgressIndicator.h) · [CircularProgressIndicator](../../src/components/CircularProgressIndicator/CircularProgressIndicator.h) · [LinearWavyProgressIndicator](../../src/components/LinearWavyProgressIndicator/LinearWavyProgressIndicator.h) · [CircularWavyProgressIndicator](../../src/components/CircularWavyProgressIndicator/CircularWavyProgressIndicator.h) · [ProgressIndicatorDefaults](../../src/components/ProgressIndicatorDefaults/ProgressIndicatorDefaults.cpp) · [状态与动效](../../src/components/LinearProgressIndicator/ProgressIndicatorBase.cpp) · [绘制](../../src/components/LinearProgressIndicator/ProgressIndicatorPainting.cpp)
