# CarouselDefaults 轮播默认值

[Carousel](Carousel.md) · [CarouselState](CarouselState.md) · [截图](../screenshots/Carousel/Variants.png)

`CarouselDefaults` 是单例。`minSmallItemSize` / `maxSmallItemSize` 为 40 / 56 dp，`itemSpacing` 和 `contentPadding` 默认为 0。吸附策略以字符串值提供：`singleAdvanceFlingBehavior`、`multiBrowseFlingBehavior` 和 `noSnapFlingBehavior`。

![Carousel 变体](../screenshots/Carousel/Variants.png)

`HorizontalMultiBrowseCarousel` 与 `HorizontalCenteredHeroCarousel` 默认使用单项吸附；`HorizontalUncontainedCarousel` 默认不吸附。组件接受 `flingBehavior` 覆盖默认策略。
