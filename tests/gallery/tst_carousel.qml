import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme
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
        function test_dragAndWheelFocus_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_dragAndWheelFocus(data) {
            Theme.setThemeMode(data.tag);
            const strip = control("carouselPreview").item;
            const state = strip.state;
            state.scrollToItem(21);
            const first = control("carouselItem-21");
            const step = Math.floor(first.width * 0.08);
            mousePress(strip, 11 * step, 100, Qt.LeftButton);
            for (let i = 10; i > 0; --i)
                mouseMove(strip, i * step, 100, 12, Qt.LeftButton);
            mouseRelease(strip, step, 100, Qt.LeftButton, Qt.NoModifier, 180);
            tryCompare(state, "isScrollInProgress", false);
            compare(state.currentItem, 22);
            const golden = control("carouselItem-22");
            compare(golden.Accessible.name, "金色峡湾");
            verify(!first.activeFocus && golden.activeFocus);
            verify(!findChild(golden, "cardFocusRing").visible);
            mouseWheel(strip, 120, 100, 0, -120, Qt.NoButton);
            tryCompare(state, "isScrollInProgress", false);
            compare(state.currentItem, 23);
            verify(!findChild(control("carouselItem-23"), "cardFocusRing").visible);
            keyClick(Qt.Key_Left);
            tryCompare(state, "isScrollInProgress", false);
            const ring = findChild(golden, "cardFocusRing");
            verify(golden.activeFocus && ring.visible);
            compare(ring.x, Appearance.card.focusOffset);
            compare(ring.y, Appearance.card.focusOffset);
            compare(ring.width, golden.width - 2 * Appearance.card.focusOffset);
            compare(ring.height, golden.height - 2 * Appearance.card.focusOffset);
            state.scrollToItem(0);
            Theme.reset();
        }

        function test_preview() {
            verify(gallery.pages.some(page => page.id === "Carousel"));
            const preview = control("carouselPreview");
            const all = control("carouselShowAll");
            const status = control("carouselStatus");
            const counter = control("carouselCounter");
            const state = preview.item.state;
            tryVerify(() => preview.item instanceof M.HorizontalMultiBrowseCarousel && preview.width > 400);
            verify(state instanceof M.CarouselState);
            compare(state.itemCount, 60);
            compare(preview.item.flingBehavior, M.CarouselDefaults.multiBrowseFlingBehavior);
            const artwork = control("carouselArtwork-0");
            const tileWidth = control("carouselItem-0").width;
            const imageWidth = artwork.width;
            const strip = preview.item;
            mousePress(strip, 388, 92, Qt.LeftButton);
            for (let i = 1; i <= 6; ++i) mouseMove(strip, 388 - i * 16, 92, 16, Qt.LeftButton);
            verify(state.isScrollInProgress);
            verify(control("carouselItem-0").width < tileWidth);
            compare(artwork.width, imageWidth);
            mouseRelease(strip, 292, 92, Qt.LeftButton, Qt.NoModifier, 170);
            tryCompare(state, "isScrollInProgress", false);
            compare(status.text, "尚未选择");
            state.scrollToItem(0);
            const first = control("carouselItem-0"), second = control("carouselItem-1");
            first.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Right);
            tryVerify(() => !state.isScrollInProgress && state.currentItem === 1);
            verify(!first.visible && !first.activeFocus && second.activeFocus);
            keyClick(Qt.Key_Return);
            compare(status.text, "已打开 · 松林晨雾");
            state.scrollToItem(0);
            mouseClick(control("carouselItem-0"));
            compare(status.text, "已打开 · 落日海湾");
            mouseClick(control("carouselNext"));
            tryVerify(() => !state.isScrollInProgress && state.currentItem === 1);
            mouseClick(control("carouselPrevious"));
            tryVerify(() => !state.isScrollInProgress && state.currentItem === 0);
            control("carousel-disableSecond").click();
            verify(!control("carouselItem-1").enabled);
            mouseClick(all);
            const choices = control("carouselChoices");
            tryVerify(() => choices.itemAtIndex(1) && !choices.itemAtIndex(1).enabled);
            compare(new Set(choices.model.map(entry => entry.text)).size, state.itemCount);
            verify(!choices.itemAtIndex(59));
            choices.positionViewAtEnd();
            tryVerify(() => !!choices.itemAtIndex(59));
            choices.itemAtIndex(59).click();
            tryVerify(() => !state.isScrollInProgress && state.currentItem === 59);
            verify(!control("carouselNext").enabled);
            mouseClick(all);
            tryVerify(() => !!choices.itemAtIndex(59) && choices.atYEnd);
            choices.positionViewAtBeginning();
            tryVerify(() => !!choices.itemAtIndex(4));
            choices.itemAtIndex(4).click();
            tryVerify(() => !state.isScrollInProgress && state.currentItem === 4);
            compare(status.text, "已打开 · 金色沙丘");
            compare(all.Accessible.name, "查看全部");

            control("carousel-layout-fullScreen").click();
            const full = preview.item;
            verify(full instanceof ListView && !all.visible);
            compare(full.orientation, ListView.Vertical);
            compare(full.snapMode, ListView.SnapOneItem);
            compare(full.spacing, 16);
            tryVerify(() => full.currentIndex === 4 && full.height === 416 && full.currentItem.height === full.height);
            full.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Down);
            tryCompare(full, "currentIndex", 5);
            tryVerify(() => full.currentItem.y === full.contentY);
            compare(counter.text, "6 / 60");
            control("carousel-layout-hero").click();
            verify(preview.item instanceof M.HorizontalMultiBrowseCarousel && all.visible);
            tryCompare(state, "currentItem", 5);
            control("carousel-layout-uncontained").click();
            verify(preview.item instanceof M.HorizontalUncontainedCarousel);
            compare(preview.item.itemSpacing, 8);
            control("carousel-layout-uncontainedMultiAspectRatio").click();
            const mixed = preview.item;
            verify(mixed instanceof ListView && mixed.orientation === ListView.Horizontal);
            tryVerify(() => mixed.currentIndex === 5 && !!mixed.itemAtIndex(6));
            verify(mixed.currentItem.width !== mixed.itemAtIndex(6).width);
            control("carousel-layout-centerAlignedHero").click();
            verify(preview.item instanceof M.HorizontalCenteredHeroCarousel);
            tryCompare(state, "currentItem", 5);
            control("carousel-layout-multiBrowse").click();
            verify(preview.item instanceof M.HorizontalMultiBrowseCarousel);
            control("carousel-preferredItemWidth-180").click();
            control("carousel-itemSpacing-4").click();
            control("carousel-outlined").click();
            control("carousel-reducedMotion").click();
            control("carousel-rtl").click();
            gallery.width = 900;
            tryVerify(() => preview.width < 360 && preview.item.LayoutMirroring.enabled);
            compare(preview.item.itemSpacing, 4);
            verify(preview.item instanceof M.HorizontalUncontainedCarousel);
            compare(preview.item.itemWidth, 180);
            compare(control("carouselItem-4").width, 180);
            compare(control("carouselItem-5").width, 180);
            control("carouselPrevious").click();
            compare(state.currentItem, 4);
            verify(!state.isScrollInProgress);
            compare(control("carouselItem-4").border.width, 1);
            control("carousel-userScrollEnabled").click();
            verify(!preview.item.userScrollEnabled);
            control("carousel-enabled").click();
            verify(!preview.item.enabled && !all.enabled && !control("carouselNext").enabled);
            control("carousel-enabled").click();
            const tile = control("carouselItem-4");
            tile.forceActiveFocus(Qt.TabFocusReason);
            keyPress(Qt.Key_Space);
            gallery.currentId = "Card";
            keyRelease(Qt.Key_Space);
            verify(!tile.activeFocus);
            compare(status.text, "已打开 · 金色沙丘");
        }
    }
}
