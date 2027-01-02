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

    Component {
        id: pairState
        M.CarouselState { itemCount: 2; initialItem: 1 }
    }
    Component {
        id: keyboardTile
        Item {
            objectName: "action-" + parent.itemIndex
            activeFocusOnTab: true
            property int activations: 0
            Keys.onReturnPressed: ++activations
            Keys.onSpacePressed: ++activations
        }
    }

    Component {
        id: swappingFactory
        M.HorizontalMultiBrowseCarousel {
            id: swapping
            width: 360; height: 160
            preferredItemWidth: 140
            state: M.CarouselState { itemCount: 8 }
            content: Item {
                Component.onCompleted: {
                    if (parent.itemIndex === 0)
                        swapping.content = keyboardTile;
                }
            }
        }
    }

    TestCase {
        name: "Carousel"
        when: windowShown

        function cleanup() { Theme.reset(); }

        function test_sharedStop_data() {
            return [
                { tag: "multiBrowse", factory: multiBrowseFactory },
                { tag: "centeredHero", factory: heroFactory },
                { tag: "uncontained", factory: uncontainedFactory }
            ];
        }
        function test_sharedStop(data) {
            const state = createTemporaryObject(pairState, scene);
            const props = { state, itemSpacing: 8, content: keyboardTile };
            props[data.factory === uncontainedFactory ? "itemWidth" : "preferredItemWidth"] = 132;
            const c = createTemporaryObject(data.factory, scene, props);
            compare(state.currentItem, 1);
            const first = c._itemMetrics(0), second = c._itemMetrics(1);
            verify(second.x + second.visibleWidth <= c.width);
            state.scrollToItem(0);
            compare(state.currentItem, 0);
            state.scrollToItem(1);
            compare(state.currentItem, 1);
            state.animateScrollToItem(0);
            compare(state.currentItem, 0);
            state.animateScrollToItem(1);
            compare(state.currentItem, 1);
            compare(state.currentItemOffsetFraction, 0);
            verify(!state.isScrollInProgress);
            compare(c._itemMetrics(0), first);
            compare(c._itemMetrics(1), second);
            c.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Home);
            compare(state.currentItem, 0);
            verify(findChild(c, "action-0").activeFocus);
            keyClick(Qt.Key_End);
            compare(state.currentItem, 1);
            verify(findChild(c, "action-1").activeFocus);
            verify(!state.isScrollInProgress);
            c.width = 180;
            verify(c._scrollOffset > 0);
            c.width = 420;
            c.LayoutMirroring.enabled = true;
            compare(c._scrollOffset, 0);
            compare(state.currentItem, 1);
            state.itemCount = 1;
            compare(state.currentItem, 0);
            compare(state.currentItemOffsetFraction, 0);
        }

        function test_cachedItemFocus_data() {
            return [{ tag: "light", rtl: false }, { tag: "dark", rtl: true }];
        }
        function test_cachedItemFocus(data) {
            Theme.setThemeMode(data.tag);
            const c = createTemporaryObject(uncontainedFactory, scene, { content: keyboardTile });
            c.LayoutMirroring.enabled = data.rtl;
            const first = findChild(c, "action-0"), second = findChild(c, "action-1");
            scene.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Tab);
            verify(first.activeFocus);
            keyClick(data.rtl ? Qt.Key_Left : Qt.Key_Right);
            tryCompare(c.state, "isScrollInProgress", false);
            compare(c.state.currentItem, 1);
            verify(!first.visible && !first.activeFocus);
            verify(second.activeFocus);
            keyClick(Qt.Key_Return);
            compare(first.activations, 0);
            compare(second.activations, 1);

            c.userScrollEnabled = false;
            const third = findChild(c, "action-2");
            third.enabled = false;
            c.state.scrollToItem(2);
            verify(!second.visible && !second.activeFocus);
            compare(scene.Window.window.activeFocusItem, c);
            keyClick(Qt.Key_Space);
            compare(second.activations, 1);
            compare(third.activations, 0);
            scene.forceActiveFocus(Qt.TabFocusReason);
            c.state.scrollToItem(0);
            verify(scene.activeFocus && first.visible && first.enabled);
            first.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Space);
            compare(first.activations, 1);
        }

        function test_previewFocusAndRetarget() {
            const c = createTemporaryObject(heroFactory, scene, { content: keyboardTile });
            c.state.scrollToItem(0);
            const first = findChild(c, "action-0"), second = findChild(c, "action-1");
            first.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Right);
            keyClick(Qt.Key_Right);
            keyClick(Qt.Key_Left);
            verify(c.state.isScrollInProgress);
            keyClick(Qt.Key_Return);
            compare(first.activations, 0);
            tryCompare(c.state, "isScrollInProgress", false);
            compare(c.state.currentItem, 1);
            verify(first.visible && !first.activeFocus && second.activeFocus);
            keyClick(Qt.Key_Return);
            compare(second.activations, 1);
        }

        function test_reentrantContent() {
            const c = createTemporaryObject(swappingFactory, scene);
            compare(c.content, keyboardTile);
            verify(!!findChild(c, "action-0"));
            c.state.scrollToItem(7);
            verify(!!findChild(c, "action-7"));
        }

        function test_detachStateDuringAnimation() {
            const c = createTemporaryObject(multiBrowseFactory, scene);
            const state = c.state;
            state.currentItemChanged.connect(() => c.state = null);
            state.animateScrollToItem(2);
            tryCompare(c, "state", null);
            verify(!state.isScrollInProgress);
            compare(c._maxScroll, 0);
        }

        function test_jumpBeforeProviderFrame() {
            const c = createTemporaryObject(multiBrowseFactory, scene);
            let count = 2;
            c.state.itemCount = () => count;
            count = 15;
            c.state.scrollToItem(14);
            compare(c.state.currentItem, 14);
            compare(c._scrollOffset, c._maxScroll);
            verify(!!findChild(c, "tile-14"));
        }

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

        function test_longDragAndRelease_data() {
            return [{ tag: "light" }, { tag: "dark", rtl: true }];
        }
        function test_longDragAndRelease(data) {
            Theme.setThemeMode(data.tag);
            const c = createTemporaryObject(multiBrowseFactory, scene, { preferredItemWidth: 120, itemSpacing: 8 });
            c.state.itemCount = 60;
            c.LayoutMirroring.enabled = !!data.rtl;
            wait(40);
            const start = data.rtl ? 16 : 404, direction = data.rtl ? 1 : -1;
            mousePress(c, start, 96, Qt.LeftButton);
            for (let i = 1; i <= 18; ++i)
                mouseMove(c, start + direction * i * 20, 96, 12, Qt.LeftButton);
            verify(c.state.isScrollInProgress);
            fuzzyCompare(c._scrollOffset, 360, 1);
            const atRelease = c.state.currentItem;
            verify(atRelease >= 2);
            mouseRelease(c, start + direction * 360, 96, Qt.LeftButton, Qt.NoModifier, 160);
            tryCompare(c.state, "isScrollInProgress", false);
            compare(c.state.currentItem, atRelease);
            fuzzyCompare(c.state.currentItemOffsetFraction, 0, 0.001);

            c.state.scrollToItem(0);
            mouseDrag(c, start, 96, direction * 320, 0, Qt.LeftButton);
            tryCompare(c.state, "isScrollInProgress", false);
            verify(c.state.currentItem >= 2 && c.state.currentItem <= 3);
        }

        function test_wheelBurstAndEndPositions() {
            const c = createTemporaryObject(multiBrowseFactory, scene, { itemSpacing: 8, preferredItemWidth: 132 });
            c.state.itemCount = 60;
            wait(30);
            verify(c._arrangement.largeCount > 1);
            for (let i = 0; i < 5; ++i)
                mouseWheel(c, 120, 90, 0, -120, Qt.NoButton, Qt.NoModifier, 4);
            tryCompare(c.state, "isScrollInProgress", false);
            compare(c.state.currentItem, 5);
            mouseWheel(c, 120, 90, 0, 240, Qt.NoButton);
            tryCompare(c.state, "isScrollInProgress", false);
            compare(c.state.currentItem, 3);
            c.state.scrollToItem(58);
            const before = c._itemMetrics(59);
            const previousOffset = c._scrollOffset;
            mouseWheel(c, 120, 90, 0, -120, Qt.NoButton);
            tryCompare(c.state, "isScrollInProgress", false);
            compare(c.state.currentItem, 59);
            verify(c._scrollOffset > previousOffset);
            const last = c._itemMetrics(59);
            verify(last.visibleWidth > before.visibleWidth);
            fuzzyCompare(last.x + last.visibleWidth, c.width, 0.01);
            fuzzyCompare(c._maxScroll, 60 * c._step - c.itemSpacing - c.width, 0.01);
            verify(!findChild(c, "tile-0"));
        }

        function test_slowDragThresholdAndFreeScroll() {
            const c = createTemporaryObject(multiBrowseFactory, scene);
            wait(20);
            function slowDrag() {
                mousePress(c, 300, 80, Qt.LeftButton);
                for (let i = 1; i <= 6; ++i) mouseMove(c, 300 - i * 10, 80, 20, Qt.LeftButton);
                mouseRelease(c, 240, 80, Qt.LeftButton, Qt.NoModifier, 180);
                tryCompare(c.state, "isScrollInProgress", false);
            }
            slowDrag();
            compare(c._scrollOffset, 0);
            c.flingBehavior = M.CarouselDefaults.noSnapFlingBehavior;
            slowDrag();
            fuzzyCompare(c._scrollOffset, 60, 1);
            c.state.animateScrollToItem(6);
            tryVerify(() => c.state.isScrollInProgress);
            c.state.scrollToItem(1);
            compare(c.state.currentItem, 1);
            verify(!c.state.isScrollInProgress);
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
