# ScrollFieldState 滚轮状态

[ScrollField](ScrollField.md) · [C++ 声明](../../src/components/ScrollFieldState/ScrollFieldState.h) · [实现](../../src/components/ScrollFieldState/ScrollFieldState.cpp) · [截图](../screenshots/ScrollField/Default.png)

`ScrollFieldState` 是非可视状态对象，`itemCount` 必填，负值按 0 处理。没有选项时 `ScrollField` 隐藏，`selectedOption` 和 `targetOption` 均为 `-1`。`index` 只用于初始化。运行期通过 `selectedOption` 读取或写入当前索引，通过 `targetOption` 和 `isScrollInProgress` 观察动画。

- `scrollToOption(option)`：停止当前滚动并立即定位。运行期写入 `selectedOption` 的效果相同。
- `animateScrollToOption(option)`：从当前位置滚动到目标。

![ScrollField 状态](../screenshots/ScrollField/Default.png)

有选项时，初始化和程序定位将越界索引限制在 `0…itemCount-1`，用户滚动则可在首尾循环。状态对象本身不创建焦点或视觉内容。业务无障碍描述由 ScrollField 的 `contentDescription` 和 `fieldAccessibilityDescription` 提供。
