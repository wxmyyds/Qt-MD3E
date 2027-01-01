# ScrollFieldState 滚轮状态

[ScrollField](ScrollField.md) · [C++ 声明](../../src/components/ScrollFieldState/ScrollFieldState.h) · [实现](../../src/components/ScrollFieldState/ScrollFieldState.cpp) · [截图](../screenshots/ScrollField/Default.png)

`ScrollFieldState` 是非可视状态对象，`itemCount` 必须为正整数，`index` 只在初始化时设置。运行期通过 `selectedOption` 读取或写入当前索引，通过 `targetOption` 和 `isScrollInProgress` 观察动画。

- `scrollToOption(option)`：立即定位。
- `animateScrollToOption(option)`：从当前位置循环动画到目标。

![ScrollField 状态](../screenshots/ScrollField/Default.png)

索引由状态对象包裹到 `0…itemCount-1`；对象本身不创建焦点或视觉内容。业务无障碍描述由 ScrollField 的 `contentDescription` 和 `fieldAccessibilityDescription` 提供。
