import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme

Rectangle {
    id: scene
    width: 640; height: 320
    color: Theme.colors.surface

    Component {
        id: multiBrowseFactory
        M.HorizontalMultiBrowseCarousel {
            id: mb
            x: 16; y: 24; width: 420; height: 200
            preferredItemWidth: 186
            state: M.CarouselState { itemCount: 8 }
            content: Rectangle {
                objectName: "tile-" + parent.itemIndex
                color: Theme.colors.primaryContainer
            }
        }
    }
    Component {
        id: uncontainedFactory
        M.HorizontalUncontainedCarousel {
            x: 16; y: 24; width: 420; height: 180
            itemWidth: 160
            state: M.CarouselState { itemCount: 6 }
            content: Rectangle { objectName: "utile-" + parent.itemIndex; color: Theme.colors.secondaryContainer }
        }
    }
    Component {
        id: heroFactory
        M.HorizontalCenteredHeroCarousel {
            x: 16; y: 24; width: 420; height: 200
            state: M.CarouselState { itemCount: 5; initialItem: 2 }
            content: Rectangle { objectName: "htile-" + parent.itemIndex; color: Theme.colors.tertiaryContainer }
        }
    }

    TestCase {
        name: "Carousel"
        when: windowShown

        function cleanup() { Theme.reset(); }

        function test_multiBrowseAndNavigation() {
            const c = createTemporaryObject(multiBrowseFactory, scene);
            wait(10);
            compare(c.state.currentItem, 0);
            verify(c._arrangement.large >= c._arrangement.small);
            verify(!!findChild(c, "tile-0"));
            c.state.animateScrollToItem(3);
            tryCompare(c.state, "isScrollInProgress", false);
            compare(c.state.currentItem, 3);
            c.state.scrollToItem(0);
            compare(c.state.currentItem, 0);
        }

        function test_heroAtBothEdges_data() { return [{ tag: "light" }, { tag: "dark" }]; }
        function test_heroAtBothEdges(data) {
            Theme.setThemeMode(data.tag);
            const c = createTemporaryObject(heroFactory, scene, { itemSpacing: 8 });
            c.state.scrollToItem(0);
            compare(c._itemMetrics(0).x, 0);
            compare(c._itemMetrics(0).visibleWidth, 324);
            compare(c._itemMetrics(2).x + c._itemMetrics(2).visibleWidth, c.width);
            c.state.scrollToItem(2);
            const middle = c._itemMetrics(2);
            compare(middle.x + middle.visibleWidth / 2, c.width / 2);
            c.state.scrollToItem(4);
            const end = c._itemMetrics(4);
            compare(end.x + end.visibleWidth, c.width);
            compare(c._itemMetrics(2).x, 0);
            c.preferredItemWidth = 156;
            compare(c._arrangement.largeCount, 2);
            compare(c._itemMetrics(4).x + c._itemMetrics(4).visibleWidth, c.width);
            c.width = 116;
            compare(c._arrangement.smallCount, 0);
            compare(c._itemMetrics(4).visibleWidth, 116);
        }

        function test_uncontainedTrailingEdgeAndCount() {
            const c = createTemporaryObject(uncontainedFactory, scene, { itemSpacing: 8 });
            c.state.scrollToItem(5);
            const last = c._itemMetrics(5);
            compare(last.x + last.visibleWidth, c.width);
            c.state.animateScrollToItem(0);
            wait(35);
            c.state.itemCount = 2;
            tryCompare(c.state, "isScrollInProgress", false);
            compare(c._scrollOffset, 0);
            compare(c.state.currentItem, 0);
            c.state.itemCount = 0;
            compare(c.state.currentItemOffsetFraction, 0);
        }

        function test_multiBrowseTrailingEdgeAndKeyboard() {
            const c = createTemporaryObject(multiBrowseFactory, scene, { itemSpacing: 8 });
            c.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_End);
            tryCompare(c.state, "isScrollInProgress", false);
            compare(c.state.currentItem, 7);
            const last = c._itemMetrics(7);
            fuzzyCompare(last.x + last.visibleWidth, c.width, 0.01);
            compare(last.visibleWidth, c._arrangement.large);
            compare(c._itemMetrics(7).x - c._itemMetrics(6).x - c._itemMetrics(6).visibleWidth, 8);
            c.LayoutMirroring.enabled = true;
            const tile = findChild(c, "tile-7");
            verify(tile !== null);
            fuzzyCompare(tile.mapToItem(c, 0, 0).x, 0, 0.01);
            c.userScrollEnabled = false;
            keyClick(Qt.Key_Home);
            verify(!c.state.isScrollInProgress);
            compare(c.state.currentItem, 7);
        }

        function test_retargetAndDrag() {
            const c = createTemporaryObject(heroFactory, scene);
            c.state.animateScrollToItem(4);
            tryVerify(() => c.state.isScrollInProgress && c._scrollOffset > 2 * c._step);
            c.state.animateScrollToItem(1);
            tryCompare(c.state, "isScrollInProgress", false);
            compare(c.state.currentItem, 1);
            mouseDrag(c, 345, 96, -190, 0, Qt.LeftButton);
            tryCompare(c.state, "isScrollInProgress", false);
            compare(c.state.currentItem, 2);
            c.userScrollEnabled = false;
            mouseDrag(c, 345, 96, -190, 0, Qt.LeftButton);
            verify(!c.state.isScrollInProgress);
            compare(c.state.currentItem, 2);
        }

        function test_uncontainedAndCenteredHero() {
            const uc = createTemporaryObject(uncontainedFactory, scene);
            wait(10);
            compare(uc._arrangement.large, 160);
            compare(uc.flingBehavior, M.CarouselDefaults.noSnapFlingBehavior);
            uc.destroy();

            const hc = createTemporaryObject(heroFactory, scene);
            wait(10);
            compare(hc.state.currentItem, 2);
            compare(hc._arrangement.largeCount, 1);
            compare(hc._arrangement.smallCount, 2);
        }
    }
}
