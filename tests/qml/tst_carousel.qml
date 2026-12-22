import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme

Item {
    id: scene
    width: 760
    height: 560
    Component {
        id: factory
        Item {
            anchors.fill: parent
            M.Button { objectName: "before"; text: "Before" }
            M.Carousel {
                id: carousel
                objectName: "view"
                x: 50; y: 70; width: 420; height: 216
                property var activations: []
                property var created: []
                onActivated: index => activations.push(index)
                model: Array.from({length: 8}, (_, i) => ({text: "Image " + i, aspectRatio: [1, 9/16, 16/9, 0.75][i % 4]}))
                delegate: Rectangle {
                    color: "#e76538"
                    Component.onCompleted: carousel.created.push(index)
                    property string label: modelData.text + ":" + index + ":" + sizeClass
                }
            }
            M.Button { objectName: "after"; text: "After"; y: 505 }
        }
    }
    TestCase {
        name: "Carousel"
        when: windowShown
        property var sample
        property var view
        function tile(i) { return findChild(view, "carouselItem-" + i); }
        function media(i) { return findChild(tile(i), "carouselMedia"); }
        function init() {
            mouseMove(scene, 4, 400);
            sample = createTemporaryObject(factory, scene);
            view = findChild(sample, "view");
            tryVerify(() => view.valid && !!tile(0));
            wait(20);
        }
        function cleanup() { Theme.reset(); }
        function settle() { tryCompare(view, "moving", false); }
        function test_frames() {
            compare(view.count, 8);
            compare(view.currentIndex, 0);
            compare(tile(0).x, 16);
            compare(tile(0).height, 200);
            compare(tile(0).y, 8);
            compare(media(0).item.label, "Image 0:0:large");
            compare(media(1).sizeClass, "medium");
            compare(media(2).sizeClass, "small");
            compare(tile(2).width, 48);
            verify(Math.abs(media(2).parallaxOffset) <= tile(2).width * Appearance.carousel.parallax);
            verify(!media(3).active);
            verify(media(0).parallaxOffset !== 0);
            view.width = 720;
            tryVerify(() => media(3).active);
            view.positionViewAtIndex(7);
            settle();
            fuzzyCompare(tile(7).x + tile(7).width, view.width - 16, 0.01);
            compare(media(7).sizeClass, "large");
            view.next();
            compare(view.currentIndex, 7);
            view.width = 340;
            tryVerify(() => Math.abs(tile(7).x + tile(7).width - 324) < 0.01);
            view.positionViewAtIndex(0);
            settle();
            view.previous();
            compare(view.currentIndex, 0);
        }
        function test_longList() {
            view.model = Array.from({length: 300}, (_, i) => ({text: "Scene " + i, aspectRatio: i % 2 ? 9/16 : 16/9}));
            wait(30);
            for (const layout of ["multiBrowse", "uncontainedMultiAspectRatio", "centerAlignedHero"]) {
                view.layout = layout;
                wait(30);
                view.created = [];
                view.positionViewAtIndex(299);
                verify(tile(299).onScreen && !view.moving);
                verify(!tile(0).contentItem.active);
                compare(tile(299).Accessible.description, "300 / 300");
                view.positionViewAtIndex(0);
                verify(tile(0).onScreen && !view.moving);
                verify(!tile(299).contentItem.active);
                verify(view.created.every(i => i < 6 || i >= 294), view.created.join(","));
                tile(150).forceActiveFocus(Qt.TabFocusReason);
                tryVerify(() => tile(150).visualFocus && tile(150).onScreen);
                keyClick(Qt.Key_Right);
                tryVerify(() => tile(151).onScreen && tile(151).visualFocus);
                view.positionViewAtIndex(0);
                wait(20);
            }
        }
        function test_lastFrames() {
            view.width = 640;
            for (let i = 4; i < view.count; ++i) {
                view.positionViewAtIndex(i);
                settle();
                compare(media(i).sizeClass, "large");
                let end = view.padding - view.itemSpacing;
                for (let j = 0; j < view.count; ++j) {
                    const item = tile(j);
                    if (item.width < 0.01)
                        continue;
                    fuzzyCompare(item.x, end + view.itemSpacing, 0.01);
                    end = item.x + item.width;
                }
                fuzzyCompare(end, view.width - view.padding, 0.01);
            }
        }
        function test_twoItemHeroAndScrollControl() {
            view.layout = "centerAlignedHero";
            view.model = view.model.slice(0, 2);
            view.minSmallItemWidth = 52;
            view.userScrollEnabled = false;
            settle();
            compare(tile(0).x, view.padding);
            compare(tile(1).width, 52);
            mouseWheel(view, 90, 90, 0, -120);
            mouseDrag(view, 305, 90, -240, 0, Qt.LeftButton, Qt.NoModifier, 14);
            settle();
            compare(view.offset, 0);
            view.next();
            settle();
            compare(view.currentIndex, 1);
            verify(view.offset > 0);
        }
        function test_hero() {
            view.layout = "hero";
            compare(tile(1).width, 48);
            compare(tile(0).width, 332);
            view.layout = "centerAlignedHero";
            view.currentIndex = 3;
            settle();
            compare(tile(3).x + tile(3).width / 2, view.width / 2);
            compare(tile(2).width, 48);
            compare(tile(4).width, 48);
            view.LayoutMirroring.enabled = true;
            verify(tile(2).x > tile(3).x);
            view.reducedMotion = true;
            view.next();
            compare(view.currentIndex, 4);
            verify(!view.moving);
            compare(media(4).parallaxOffset, 0);
            compare(tile(4).width, tile(5).width);
        }
        function test_freeScroll() {
            view.layout = "uncontained";
            view.preferredItemWidth = 190;
            wait(20);
            compare(tile(0).width, 190);
            compare(tile(1).x, 214);
            mouseWheel(view, 50, 50, 0, -120);
            tryCompare(view, "offset", 120);
            view.layout = "uncontainedMultiAspectRatio";
            compare(tile(0).width, 200);
            compare(tile(1).width, 112.5);
            fuzzyCompare(tile(2).width, 200 * 16 / 9, 0.01);
            view.positionViewAtIndex(7);
            settle();
            fuzzyCompare(tile(7).x + tile(7).width, view.width, 0.01);
            view.width = 600;
            tryVerify(() => Math.abs(tile(7).x + tile(7).width - view.width) < 0.01);
        }
        function test_keyboard() {
            compare(view.Accessible.role, Accessible.Grouping);
            compare(tile(0).Accessible.name, "Image 0");
            compare(tile(0).Accessible.description, "1 / 8");
            view.model = view.model.map((entry, i) => ({text: entry.text, enabled: i !== 1}));
            findChild(sample, "before").forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Tab);
            tryVerify(() => tile(0).visualFocus);
            compare(findChild(tile(0), "carouselState").activeOpacity, 0.10);
            keyClick(Qt.Key_Right);
            tryVerify(() => tile(2).visualFocus);
            keyClick(Qt.Key_Return);
            keyClick(Qt.Key_Space);
            compare(view.activations, [2, 2]);
            keyClick(Qt.Key_Tab);
            tryVerify(() => tile(3).visualFocus && tile(3).onScreen);
            compare(view.currentIndex, 3);
            view.LayoutMirroring.enabled = true;
            keyClick(Qt.Key_Left);
            tryVerify(() => tile(4).visualFocus);
            keyClick(Qt.Key_Down);
            tryVerify(() => findChild(sample, "after").activeFocus);
        }
        function test_wheelReleasesOffscreenFocus() {
            view.layout = "hero";
            wait(30);
            const first = tile(0);
            first.forceActiveFocus(Qt.TabFocusReason);
            mouseWheel(view, 90, 90, -120, 0);
            settle();
            compare(view.currentIndex, 1);
            verify(!first.onScreen && !first.activeFocus);
            keyClick(Qt.Key_Return);
            compare(view.activations, []);
            view.enabled = false;
            mouseWheel(view, 90, 90, 0, -120);
            compare(view.currentIndex, 1);
        }
        function test_fineWheel() {
            view.layout = "hero";
            wait(30);
            for (let i = 0; i < 6; ++i)
                mouseWheel(view, 90, 90, -12, 0);
            for (let i = 0; i < 4; ++i)
                mouseWheel(view, 90, 90, 12, 0);
            verify(view.offset > 0 && view.offset < tile(0).width, "offset=" + view.offset + ", index=" + view.currentIndex);
            settle();
            compare(view.currentIndex, 0);
            compare(view.offset, 0);
            for (let i = 0; i < 10; ++i)
                mouseWheel(view, 90, 90, 0, -12);
            settle();
            compare(view.currentIndex, 1);
            mouseWheel(view, 90, 90, 0, -30);
            view.positionViewAtIndex(5);
            wait(150);
            compare(view.currentIndex, 5);
            verify(!view.moving);
        }
        function test_dragAndWheel() {
            view.layout = "hero";
            wait(30);
            mouseDrag(view, 305, 90, -240, 0, Qt.LeftButton, Qt.NoModifier, 14);
            settle();
            compare(view.currentIndex, 1);
            compare(view.activations, []);
            compare(tile(1).x, 16);
            mouseWheel(view, 90, 90, 0, -120);
            settle();
            compare(view.currentIndex, 2);
            const touch = touchEvent(view);
            touch.press(0, view, 310, 80).commit();
            touch.move(0, view, 260, 80).commit();
            touch.move(0, view, 70, 80).commit();
            touch.release(0, view, 70, 80).commit();
            settle();
            compare(view.currentIndex, 3);
            compare(view.activations, []);
        }
        function test_fullScreen() {
            view.layout = "fullScreen";
            verify(!view.valid);
            view.width = 230;
            view.height = 410;
            tryVerify(() => view.valid && !!tile(0));
            compare(tile(0).corner, 0);
            compare(tile(0).width, 230);
            compare(tile(0).height, 410);
            compare(tile(1).y, 426);
            mouseDrag(view, 120, 360, 0, -280, Qt.LeftButton, Qt.NoModifier, 14);
            settle();
            compare(view.currentIndex, 1);
            compare(tile(1).y, 0);
            tile(1).forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Down);
            tryVerify(() => tile(2).visualFocus && tile(2).y === 0);
        }
        function test_feedback_data() { return [{tag: "dark", dark: true}, {tag: "light", dark: false}]; }
        function test_feedback(data) {
            Theme.setDark(data.dark);
            const first = tile(0);
            const shadow = findChild(first, "carouselShadow");
            const state = findChild(first, "carouselState");
            const ripple = findChild(first, "carouselRipple");
            compare(first.corner, 28);
            compare(shadow.targetElevation, 0);
            mouseMove(first, 42, 42);
            tryCompare(state, "activeOpacity", 0.08);
            compare(shadow.targetElevation, 1);
            mousePress(first, 42, 42);
            verify(ripple.active);
            compare(shadow.targetElevation, 0);
            tryCompare(first, "corner", 24);
            mouseRelease(first, 42, 42);
            compare(view.activations, [0]);
            view.enabled = false;
            mouseClick(first);
            compare(view.activations, [0]);
            compare(media(0).opacity, 0.38);
            verify(!ripple.active);
        }
        function test_changes() {
            view.currentIndex = 6;
            view.model = [{text: "Only"}];
            tryCompare(view, "currentIndex", 0);
            compare(tile(0).width, 388);
            view.model = [];
            tryCompare(view, "currentIndex", -1);
            compare(view.offset, 0);
            view.model = [{text: " "}];
            verify(!view.valid);
            view.model = [{text: "One", aspectRatio: 3}];
            view.layout = "uncontainedMultiAspectRatio";
            verify(!view.valid);
            view.layout = "hero";
            tryCompare(view, "currentIndex", 0);
            view.layout = "unknown";
            verify(!view.valid);
        }
    }
}
