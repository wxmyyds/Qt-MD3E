# CarouselDefaults 轮播默认值

[Carousel](Carousel.md) · [CarouselState](CarouselState.md) · [截图](../screenshots/Carousel/Variants.png)

`CarouselDefaults` 是单例。`minSmallItemSize` / `maxSmallItemSize` 为 40 / 56 dp，`itemSpacing` 和 `contentPadding` 默认为 0。吸附策略以字符串值提供：`singleAdvanceFlingBehavior`、`multiBrowseFlingBehavior` 和 `noSnapFlingBehavior`。

![Carousel 变体](../screenshots/Carousel/Variants.png)

`HorizontalMultiBrowseCarousel` 与 `HorizontalCenteredHeroCarousel` 默认使用单项吸附；`HorizontalUncontainedCarousel` 默认不吸附。单项吸附按松手时的位置限制惯性距离，不限制拖动过程。设置 `flingBehavior: M.CarouselDefaults.multiBrowseFlingBehavior` 可以让轮播在甩动后跨多项减速再吸附；`noSnapFlingBehavior` 保留自然滑行终点。
