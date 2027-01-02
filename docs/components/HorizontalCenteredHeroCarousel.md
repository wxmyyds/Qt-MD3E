# HorizontalCenteredHeroCarousel

[Carousel](Carousel.md) · [C++ 接口](../../src/components/HorizontalCenteredHeroCarousel/HorizontalCenteredHeroCarousel.h) · [布局](../../src/components/HorizontalMultiBrowseCarousel/CarouselLayout.cpp) · [滚动与吸附](../../src/components/HorizontalMultiBrowseCarousel/CarouselMotion.cpp) · [截图](../screenshots/Carousel/Variants.png)

CenteredHero 在中间页两侧保留小预览；首项贴起始边，末项贴结束边。默认使用单项吸附。必填 `state` 和 `content`，`preferredItemWidth` 默认 `-1`，表示按可用宽度安排一个大项。指定较小的目标宽度可以容纳多个大项。

![HorizontalCenteredHeroCarousel](../screenshots/Carousel/Variants.png)
