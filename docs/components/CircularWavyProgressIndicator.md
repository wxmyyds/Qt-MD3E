# CircularWavyProgressIndicator

[ProgressIndicator 用法与交互](ProgressIndicator.md) · [M3 规格](https://m3.material.io/components/progress-indicators/specs) · [C++ 声明](../../src/components/CircularWavyProgressIndicator/CircularWavyProgressIndicator.h) · [构造](../../src/components/CircularWavyProgressIndicator/CircularWavyProgressIndicator.cpp) · [状态与动效](../../src/components/LinearProgressIndicator/ProgressIndicatorBase.cpp) · [绘制](../../src/components/LinearProgressIndicator/ProgressIndicatorPainting.cpp) · [示例场景](../../tools/screenshots/ProgressIndicator/Variants.qml)

在圆形轨道上绘制波浪进度。保持宽高相等并预留波峰空间；确定模式和循环模式共用波长和速度配置。

![ProgressIndicator · CircularWavyProgressIndicator 的使用场景](../screenshots/ProgressIndicator/Variants.png)

**属性**

- `real`：`progress`、`strokeWidth`、`trackStrokeWidth`、`gapSize`、`wavelength`、`waveSpeed`
- `color`：`color`、`trackColor`
- `int`：`strokeCap`
- `var`：`amplitude`
