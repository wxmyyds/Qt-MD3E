import QtQuick
import QtTest
import QtMD3E.Gallery

Item {
    width: 1160
    height: 810
    Gallery { id: gallery; width: parent.width; height: parent.height; currentId: "Carousel" }
    TestCase {
        name: "GalleryCarousel"
        when: windowShown
        function control(name) {
            const result = findChild(gallery, name);
            verify(result !== null, name);
            return result;
        }
        function test_preview() {
            verify(gallery.pages.some(page => page.id === "Carousel"));
            const strip = control("currentCarousel");
            const all = control("carouselShowAll");
            const status = control("carouselStatus");
            tryVerify(() => strip.visible && strip.valid && strip.width > 400);
            compare(strip.count, 60);
            compare(new Set(strip.model.map(entry => entry.text)).size, strip.count);
            mouseClick(control("carouselItem-0"));
            compare(status.text, "已打开 · 落日海湾");
            mouseClick(control("carouselNext"));
            compare(strip.currentIndex, 1);
            mouseClick(control("carouselPrevious"));
            compare(strip.currentIndex, 0);
            control("carousel-disableSecond").click();
            verify(!control("carouselItem-1").enabled);
            mouseClick(all);
            const choices = control("carouselChoices");
            tryVerify(() => choices.itemAtIndex(1) && !choices.itemAtIndex(1).enabled);
            verify(!choices.itemAtIndex(59));
            choices.positionViewAtEnd();
            tryVerify(() => !!choices.itemAtIndex(59));
            choices.itemAtIndex(59).click();
            compare(strip.currentIndex, 59);
            tryVerify(() => control("carouselItem-59").onScreen);
            verify(!control("carouselNext").enabled);
            mouseClick(all);
            tryVerify(() => !!choices.itemAtIndex(59) && choices.atYEnd);
            choices.positionViewAtBeginning();
            tryVerify(() => !!choices.itemAtIndex(4));
            choices.itemAtIndex(4).click();
            compare(strip.currentIndex, 4);
            compare(status.text, "已打开 · 金色沙丘");
            compare(all.text, "查看全部");
            for (const layout of ["fullScreen", "hero", "uncontained", "uncontainedMultiAspectRatio", "centerAlignedHero", "multiBrowse"]) {
                control("carousel-layout-" + layout).click();
                tryVerify(() => strip.layout === layout && strip.valid && !strip.moving);
                compare(all.visible, layout !== "fullScreen");
                compare(strip.itemSpacing, layout === "fullScreen" ? 16 : 8);
                tryVerify(() => control("carouselItem-4").onScreen);
            }
            control("carousel-preferredItemWidth-180").click();
            control("carousel-itemSpacing-4").click();
            control("carousel-outlined").click();
            control("carousel-reducedMotion").click();
            control("carousel-rtl").click();
            gallery.width = 900;
            tryVerify(() => strip.width < 360 && strip.outlined && strip.rtl && strip.reducedMotion);
            compare(strip.itemSpacing, 4);
            compare(control("carouselItem-4").width, 180);
            control("carousel-enabled").click();
            verify(!strip.enabled && !all.enabled && !control("carouselNext").enabled);
            control("carousel-enabled").click();
            control("carouselItem-4").forceActiveFocus(Qt.TabFocusReason);
            keyPress(Qt.Key_Space);
            gallery.currentId = "Card";
            keyRelease(Qt.Key_Space);
            verify(!control("carouselItem-4").activeFocus);
            compare(status.text, "已打开 · 金色沙丘");
        }
    }
}
