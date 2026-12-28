# CarouselState 轮播状态

[Carousel](Carousel.md) · [源码](../../src/components/CarouselState/CarouselState.qml) · [截图](../screenshots/Carousel/Variants.png)

`CarouselState` 是非可视状态对象。设置 `initialItem` 和 `itemCount` 后，通过只读的 `currentItem`、`currentItemOffsetFraction`、`isScrollInProgress` 观察位置。

- `scrollToItem(item)`：立即定位并取消动画。
- `animateScrollToItem(item)`：使用当前轮播的吸附动效定位。
- `itemCount` 可为整数或返回整数的函数，索引自动限制在有效范围。

![轮播状态驱动的三个横向变体](../screenshots/Carousel/Variants.png)

这对应 Compose 的 `CarouselState`；QML 用对象声明代替 `rememberCarouselState`，并由轮播组件写入内部位置。
