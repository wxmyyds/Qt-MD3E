# CircularProgressIndicator

[ProgressIndicator 用法与交互](ProgressIndicator.md) · [M3 规格](https://m3.material.io/components/progress-indicators/specs) · [C++ 声明](../../src/components/CircularProgressIndicator/CircularProgressIndicator.h) · [构造](../../src/components/CircularProgressIndicator/CircularProgressIndicator.cpp) · [状态与动效](../../src/components/LinearProgressIndicator/ProgressIndicatorBase.cpp) · [绘制](../../src/components/LinearProgressIndicator/ProgressIndicatorPainting.cpp) · [示例场景](../../tools/screenshots/ProgressIndicator/Variants.qml)

环形进度。`progress` 控制完成弧长，未提供时使用循环弧段；任务名称应通过 `Accessible.name` 指明。

![ProgressIndicator · CircularProgressIndicator 的使用场景](../screenshots/ProgressIndicator/Variants.png)

**属性**

- `real`：`progress`、`strokeWidth`、`gapSize`
- `color`：`color`、`trackColor`
- `int`：`strokeCap`
