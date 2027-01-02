# LinearProgressIndicator

[ProgressIndicator 用法与交互](ProgressIndicator.md) · [M3 规格](https://m3.material.io/components/progress-indicators/specs) · [C++ 声明](../../src/components/LinearProgressIndicator/LinearProgressIndicator.h) · [构造](../../src/components/LinearProgressIndicator/LinearProgressIndicator.cpp) · [状态与动效](../../src/components/LinearProgressIndicator/ProgressIndicatorBase.cpp) · [绘制](../../src/components/LinearProgressIndicator/ProgressIndicatorPainting.cpp) · [示例场景](../../tools/screenshots/ProgressIndicator/Variants.qml)

平直线性进度，适合内容区域顶部。`progress` 为 0–1 时展示完成比例，省略时显示循环运动；终点标记由 `drawStopIndicator` 控制。

![ProgressIndicator · LinearProgressIndicator 的使用场景](../screenshots/ProgressIndicator/Variants.png)

**属性**

- `real`：`progress`、`strokeWidth`、`gapSize`、`stopSize`
- `color`：`color`、`trackColor`
- `int`：`strokeCap`
- `bool`：`drawStopIndicator`
