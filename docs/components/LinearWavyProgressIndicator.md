# LinearWavyProgressIndicator

[ProgressIndicator 用法与交互](ProgressIndicator.md) · [M3 规格](https://m3.material.io/components/progress-indicators/specs) · [C++ 声明](../../src/components/LinearWavyProgressIndicator/LinearWavyProgressIndicator.h) · [构造](../../src/components/LinearWavyProgressIndicator/LinearWavyProgressIndicator.cpp) · [状态与动效](../../src/components/LinearProgressIndicator/ProgressIndicatorBase.cpp) · [绘制](../../src/components/LinearProgressIndicator/ProgressIndicatorPainting.cpp) · [示例场景](../../tools/screenshots/ProgressIndicator/Variants.qml)

线性波浪进度。`wavelength` 控制波长，`waveSpeed` 控制传播速度；`amplitude` 决定随进度变化的振幅。

![ProgressIndicator · LinearWavyProgressIndicator 的使用场景](../screenshots/ProgressIndicator/Variants.png)

**属性**

- `real`：`progress`、`strokeWidth`、`trackStrokeWidth`、`gapSize`、`stopSize`、`wavelength`、`waveSpeed`
- `color`：`color`、`trackColor`
- `int`：`strokeCap`
- `bool`：`drawStopIndicator`
- `var`：`amplitude`
