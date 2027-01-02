import QtQuick
import QtTest
import MD3E.Components as M
import MD3E.Theme

Item {
    id: scene
    width: 640
    height: 480

    property int changeCount: 0
    property int finishCount: 0
    property real lastValue: -1
    property real lastStart: -1
    property real lastEnd: -1

    Component {
        id: standardComp
        Item {
            width: 320; height: 120
            property alias slider: sl
            property alias sliderState: st
            M.SliderState { id: st; value: 50; trackRange: Qt.point(0, 100) }
            M.Slider {
                id: sl
                anchors.centerIn: parent
                width: 240
                state: st
                Accessible.name: "Brightness"
                onValueChange: v => { scene.changeCount++; scene.lastValue = v; }
                onValueChangeFinished: scene.finishCount++
            }
        }
    }

    Component {
        id: sourceComp
        QtObject {
            property bool hovered: false
            property bool focused: false
            property bool pressed: false
        }
    }

    Component {
        id: discreteComp
        Item {
            width: 320; height: 120
            property alias slider: sl
            property alias sliderState: st
            M.SliderState { id: st; value: 20; steps: 4; trackRange: Qt.point(0, 100) }
            M.Slider {
                id: sl
                anchors.centerIn: parent
                width: 240
                state: st
                showValueIndicator: true
                onValueChange: v => { scene.changeCount++; scene.lastValue = v; }
                onValueChangeFinished: scene.finishCount++
            }
        }
    }

    Component {
        id: centeredComp
        Item {
            width: 320; height: 120
            property alias slider: sl
            property alias sliderState: st
            M.SliderState { id: st; value: 0; trackRange: Qt.point(-50, 50) }
            M.Slider {
                id: sl
                anchors.centerIn: parent
                width: 240
                state: st
                track: M.SliderCenteredTrack {
                    sliderState: st
                    enabled: sl.enabled
                    sliderSize: sl.sliderSize
                    colors: sl.colors
                }
                onValueChange: v => { scene.changeCount++; scene.lastValue = v; }
                onValueChangeFinished: scene.finishCount++
            }
        }
    }

    Component {
        id: verticalComp
        Item {
            width: 140; height: 320
            property alias slider: sl
            property alias sliderState: st
            M.SliderState { id: st; value: 25; trackRange: Qt.point(0, 100) }
            M.VerticalSlider {
                id: sl
                anchors.centerIn: parent
                height: 240
                state: st
                onValueChange: v => { scene.changeCount++; scene.lastValue = v; }
                onValueChangeFinished: scene.finishCount++
            }
        }
    }

    Component {
        id: rangeComp
        Item {
            width: 360; height: 120
            property alias slider: sl
            property alias rangeState: st
            M.RangeSliderState { id: st; startValue: 20; endValue: 80; trackRange: Qt.point(0, 100) }
            M.RangeSlider {
                id: sl
                anchors.centerIn: parent
                width: 260
                state: st
                showValueIndicator: true
                Accessible.name: "Price"
                onValueChange: (s, e) => { scene.changeCount++; scene.lastStart = s; scene.lastEnd = e; }
                onValueChangeFinished: scene.finishCount++
            }
        }
    }

    Component {
        id: sizedIconComp
        Item {
            width: 360; height: 160
            property alias slider: sl
            property alias sliderState: st
            property int sz: M.SliderDefaults.Medium
            property string iconName: "volume_up"
            M.SliderState { id: st; value: 60; trackRange: Qt.point(0, 100) }
            M.Slider {
                id: sl
                anchors.centerIn: parent
                width: 260
                state: st
                sliderSize: parent.sz
                track: M.SliderTrack {
                    sliderState: st
                    enabled: sl.enabled
                    sliderSize: sl.sliderSize
                    colors: sl.colors
                    insetIcon: sl.parent.iconName
                }
            }
        }
    }

    TestCase {
        name: "Slider"
        when: windowShown

        function init() {
            scene.changeCount = 0;
            scene.finishCount = 0;
            scene.lastValue = -1;
            scene.lastStart = -1;
            scene.lastEnd = -1;
            Theme.setThemeMode("light");
        }

        function test_stateNormalizationAndSteps() {
            const host = createTemporaryObject(discreteComp, scene);
            verify(host !== null);
            const st = host.sliderState;
            compare(st.tickFractions.length, 6);
            compare(st.value, 20);
            st.value = 33;
            compare(st.value, 40);
            st.value = 150;
            compare(st.value, 100);
            st.value = -10;
            compare(st.value, 0);
            st.shouldAutoSnap = false;
            st.value = 33;
            compare(st.value, 33);
        }

        function test_standardDragAndTap() {
            const host = createTemporaryObject(standardComp, scene);
            const sl = host.slider, st = host.sliderState;
            waitForRendering(sl);
            const focusHost = findChild(sl, "sliderFocusHost");
            verify(focusHost !== null);
            compare(focusHost.Accessible.role, Accessible.Slider);
            compare(focusHost.Accessible.name, "Brightness");
            compare(sl.implicitHeight, 48);

            // Click near 75% of track — mouse interaction must NOT show keyboard focus ring.
            const ring = findChild(sl, "sliderFocusRing");
            verify(ring !== null);
            mousePress(sl, sl.width * 0.75, sl.height / 2);
            verify(st.isDragging);
            compare(ring.visible, false);
            const handle = findChild(sl, "sliderHandle");
            verify(handle !== null);
            tryCompare(handle, "width", Appearance.slider.activeHandleWidth);
            mouseMove(sl, sl.width * 0.9, sl.height / 2);
            mouseRelease(sl, sl.width * 0.9, sl.height / 2);
            verify(!st.isDragging);
            compare(ring.visible, false);
            verify(st.value > 80);
            verify(scene.changeCount > 0);
            compare(scene.finishCount, 1);
            tryCompare(handle, "width", Appearance.slider.handleWidth);
        }

        function test_keyboardNavigationAndFocusRing() {
            const host = createTemporaryObject(discreteComp, scene);
            const sl = host.slider, st = host.sliderState;
            waitForRendering(sl);

            sl.forceActiveFocus(Qt.TabFocusReason);
            verify(sl.activeFocus);
            const ring = findChild(sl, "sliderFocusRing");
            verify(ring !== null);
            tryCompare(ring, "visible", true);

            const bubble = findChild(sl, "sliderValueIndicator");
            verify(bubble !== null);
            tryCompare(bubble, "shown", true);

            keyClick(Qt.Key_Right);
            compare(st.value, 40);
            compare(scene.finishCount, 1);

            keyClick(Qt.Key_End);
            compare(st.value, 100);
            keyClick(Qt.Key_Home);
            compare(st.value, 0);

            // Disabled slider ignores input and hides focus ring.
            sl.enabled = false;
            keyClick(Qt.Key_Right);
            compare(st.value, 0);
            compare(ring.visible, false);
        }

        function test_rtlReversesDirection() {
            const host = createTemporaryObject(standardComp, scene);
            const sl = host.slider, st = host.sliderState;
            sl.LayoutMirroring.enabled = true;
            waitForRendering(sl);
            st.value = 50;
            sl.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Left);
            verify(st.value > 50);
            keyClick(Qt.Key_Right);
            fuzzyCompare(st.value, 50, 0.01);
        }

        function test_visibleTicks() {
            for (const component of [standardComp, verticalComp, rangeComp]) {
                const host = createTemporaryObject(component, scene);
                const sl = host.slider;
                sl.sliderSize = M.SliderDefaults.XLarge;
                sl.state.steps = 9;
                const range = component === rangeComp;
                if (range) sl.state.startValue = 10;
                else sl.state.value = 10;
                waitForRendering(sl);
                const thumb = findChild(sl, range ? "rangeStartSlot" : "sliderThumbSlot");
                mouseClick(sl, thumb.x + thumb.width / 2, thumb.y + thumb.height / 2);
                compare(range ? sl.state.startValue : sl.state.value, 10);
                sl.visible = false;
            }
        }

        function test_rangeChange() {
            const st = createTemporaryObject(standardComp, scene).sliderState;
            st.trackRange = Qt.point(0, 25);
            compare(st.value, 25);
            st.trackRange = Qt.point(-50, 0);
            compare(st.value, 0);
        }

        function test_swapWhileDragging() {
            for (const component of [standardComp, rangeComp]) {
                const sl = createTemporaryObject(component, scene).slider;
                const replacement = createTemporaryObject(component, scene);
                replacement.visible = false;
                const old = sl.state;
                const next = replacement.slider.state;
                mousePress(sl, 60, sl.height / 2);
                verify(old.isDragging);
                sl.state = next;
                mouseMove(sl, 120, sl.height / 2);
                mouseRelease(sl, 120, sl.height / 2);
                verify(!old.isDragging && !next.isDragging);
                compare(scene.finishCount, 0);
                sl.visible = false;
            }
        }

        function test_releasePosition() {
            for (const component of [standardComp, verticalComp, rangeComp]) {
                const sl = createTemporaryObject(component, scene).slider;
                const vertical = component === verticalComp;
                const before = scene.finishCount;
                mousePress(sl, vertical ? 24 : 40, vertical ? 40 : 24);
                mouseRelease(sl, vertical ? 24 : 160, vertical ? 160 : 24);
                const value = component === rangeComp ? sl.state.startValue : sl.state.value;
                verify(value > 60 && value < 70);
                compare(scene.finishCount, before + 1);
                verify(!sl.state.isDragging);
                sl.visible = false;
            }
        }

        function test_hiddenFocus() {
            const host = createTemporaryObject(discreteComp, scene);
            const sl = host.slider, st = host.sliderState;
            const source = createTemporaryObject(sourceComp, scene);
            sl.interactionSource = source;
            sl.forceActiveFocus(Qt.TabFocusReason);
            verify(source.focused && st._visualFocus);
            host.visible = false;
            keyClick(Qt.Key_Right);
            findChild(sl, "sliderFocusHost").Accessible.increaseAction();
            compare(st.value, 20);
            compare(scene.finishCount, 0);
            verify(!source.focused && !st._visualFocus && !sl.activeFocus);
            verify(!findChild(sl, "sliderValueIndicator").shown);
            host.visible = true;
            sl.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Right);
            compare(st.value, 40);
            sl.state = null;
            verify(!st._visualFocus && !findChild(sl, "sliderValueIndicator").shown);
        }

        function test_interruptKeyboardFocus_data() {
            return [{tag: "disable", key: Qt.Key_End}, {tag: "transfer", key: Qt.Key_Right},
                    {tag: "space", key: Qt.Key_Space}, {tag: "replace", key: Qt.Key_Home},
                    {tag: "detach", key: Qt.Key_End}];
        }

        function test_interruptKeyboardFocus(data) {
            const host = createTemporaryObject(standardComp, scene);
            const sl = host.slider, st = host.sliderState;
            const other = createTemporaryObject(standardComp, scene, {visible: false});
            sl.forceActiveFocus(Qt.MouseFocusReason);
            const interrupt = () => {
                if (!st._visualFocus) return;
                if (data.tag === "disable") sl.enabled = false;
                else if (data.tag === "replace") sl.state = other.sliderState;
                else if (data.tag === "detach") sl.state = null;
                else scene.forceActiveFocus();
            };
            st._visualFocusChanged.connect(interrupt);
            keyClick(data.key);
            st._visualFocusChanged.disconnect(interrupt);
            if (data.tag === "replace") compare(sl.state, other.sliderState);
            else if (data.tag === "detach") compare(sl.state, null);
            else verify(!sl.activeFocus);
            verify(!st._visualFocus);
            compare(st.value, 50);
            compare(other.sliderState.value, 50);
            compare(scene.changeCount, 0);
            compare(scene.finishCount, 0);
        }

        function test_detachDuringNotification() {
            const sl = createTemporaryObject(standardComp, scene).slider;
            const source = createTemporaryObject(sourceComp, scene);
            mouseMove(scene, 500, 400);
            sl.interactionSource = source;
            source.hoveredChanged.connect(() => {
                if (source.hovered) sl.interactionSource = null;
            });
            mouseMove(sl, 40, 24);
            compare(sl.interactionSource, null);
            verify(!source.hovered);
            const st = sl.state;
            st._verticalChanged.connect(() => { if (st._vertical) sl.state = null; });
            sl.vertical = true;
            compare(sl.state, null);
            sl.state = st;
            verify(st._vertical);
            compare(st._thumbWidth, findChild(sl, "sliderThumbSlot").width);
        }

        function test_formatterWork() {
            const sl = createTemporaryObject(standardComp, scene).slider;
            let calls = 0;
            sl.valueFormatter = value => { ++calls; return value + "%"; };
            sl.state.value = 20;
            mouseMove(sl, 40, 24);
            compare(calls, 0);
            sl.showValueIndicator = true;
            sl.forceActiveFocus(Qt.TabFocusReason);
            compare(findChild(sl, "sliderValueIndicator").text, "20%");
            const before = calls;
            mouseMove(sl, 50, 24);
            mouseMove(sl, 60, 24);
            compare(calls, before);
        }

        function test_overlap() {
            const sl = createTemporaryObject(rangeComp, scene).slider;
            sl.state.startValue = 50;
            sl.state.endValue = 50;
            mousePress(sl, sl.width / 2, sl.height / 2);
            mouseMove(sl, 40, sl.height / 2);
            mouseRelease(sl, 40, sl.height / 2);
            verify(sl.state.startValue < 20);
            compare(sl.state.endValue, 50);
        }

        function test_inputSwitch() {
            const sl = createTemporaryObject(standardComp, scene).slider;
            const focus = findChild(sl, "sliderFocusHost");
            const ring = findChild(sl, "sliderFocusRing");
            sl.forceActiveFocus(Qt.TabFocusReason);
            verify(ring.visible);
            mouseClick(sl, 120, 24);
            verify(focus.activeFocus && !ring.visible);
            keyPress(Qt.Key_Space);
            keyClick(Qt.Key_Right);
            keyRelease(Qt.Key_Space);
            compare(sl.state.value, 60);
            verify(ring.visible);
            focus.Accessible.decreaseAction();
            compare(sl.state.value, 59);
            mouseClick(sl, 120, 24);
            verify(!ring.visible);
        }

        function test_fractionalLabel() {
            const sl = createTemporaryObject(discreteComp, scene).slider;
            sl.state.trackRange = Qt.point(0, 1);
            sl.state.value = 0.4;
            compare(findChild(sl, "sliderValueIndicator").text, "0.4");
        }

        function test_trackGeometry() {
            const sl = createTemporaryObject(sizedIconComp, scene).slider;
            sl.sliderSize = M.SliderDefaults.XLarge;
            const track = findChild(sl, "sliderTrackLoader").item;
            sl.state.value = 95;
            for (const stop of track._segments.stops)
                verify(stop.pos >= track._segments.trailInactive.start + Appearance.slider.stopSize / 2);
            sl.state.steps = 3;
            sl.state.value = 25;
            track.trackCornerSize = 0;
            compare(sl._thumbPos, track._endPos);
            mouseClick(sl, sl.width / 4, sl.height / 2);
            compare(sl.state.value, 25);
        }

        function test_bubbleExit() {
            const sl = createTemporaryObject(rangeComp, scene).slider;
            const bubble = findChild(sl, "rangeValueIndicator");
            mousePress(sl, 52, 24);
            tryCompare(bubble, "opacity", 1);
            const x = bubble.x, label = bubble.text;
            mouseRelease(sl, 52, 24);
            verify(!bubble.shown);
            compare(bubble.x, x);
            compare(bubble.text, label);
            tryCompare(bubble, "opacity", 0);
        }

        function test_centeredTrack() {
            const host = createTemporaryObject(centeredComp, scene);
            const sl = host.slider, st = host.sliderState;
            waitForRendering(sl);
            compare(st.value, 0);
            fuzzyCompare(st.coercedValueAsFraction, 0.5, 0.001);
            const track = findChild(sl, "sliderTrackLoader").item;
            compare(track._segments.leadInactive.end, track._centerPos - track._endGap);
            compare(track._segments.trailInactive.start, track._centerPos + track._endGap);
            st.value = -25;
            fuzzyCompare(st.coercedValueAsFraction, 0.25, 0.001);
            st.value = 25;
            fuzzyCompare(st.coercedValueAsFraction, 0.75, 0.001);
        }

        function test_verticalSlider() {
            const host = createTemporaryObject(verticalComp, scene);
            const sl = host.slider, st = host.sliderState;
            waitForRendering(sl);
            compare(sl.vertical, true);
            compare(sl.topToBottom, true);
            sl.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Down);
            compare(st.value, 26);
            sl.topToBottom = false;

            // Up increases when topToBottom is false (0 at bottom).
            sl.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Up);
            verify(st.value > 25);

            // Drag towards top increases value.
            mousePress(sl, sl.width / 2, sl.height * 0.2);
            mouseRelease(sl, sl.width / 2, sl.height * 0.2);
            verify(st.value > 65);
        }

        function test_rangeSliderNonCrossingAndSingleBubble() {
            const host = createTemporaryObject(rangeComp, scene);
            const sl = host.slider, st = host.rangeState;
            waitForRendering(sl);
            compare(st.startValue, 20);
            compare(st.endValue, 80);

            // Programmatic clamping prevents crossing.
            st.startValue = 95;
            compare(st.startValue, 80);
            st.startValue = 20;
            st.endValue = 5;
            compare(st.endValue, 20);
            st.endValue = 80;

            // Drag start thumb rightwards, cannot cross endValue; mouse must not show focus ring.
            const bubble = findChild(sl, "rangeValueIndicator");
            const startRing = findChild(findChild(sl, "rangeStartSlot"), "sliderFocusRing");
            verify(startRing !== null);
            mousePress(sl, sl.width * 0.2, sl.height / 2);
            verify(st.isDragging);
            verify(bubble.shown);
            compare(startRing.visible, false);
            mouseMove(sl, sl.width * 0.95, sl.height / 2);
            mouseRelease(sl, sl.width * 0.95, sl.height / 2);
            compare(startRing.visible, false);
            fuzzyCompare(st.startValue, 80, 0.5);
            compare(st.endValue, 80);

            // Keyboard focus on end thumb moves endValue independently.
            st.startValue = 20;
            st.endValue = 60;
            const endFocus = findChild(sl, "rangeEndThumb");
            verify(endFocus !== null);
            endFocus.forceActiveFocus(Qt.TabFocusReason);
            keyClick(Qt.Key_Right);
            verify(st.endValue > 60);
            verify(bubble.shown);
        }

        function test_sizesAndInsetIcon() {
            const host = createTemporaryObject(sizedIconComp, scene);
            const sl = host.slider, st = host.sliderState;
            waitForRendering(sl);
            const icon = findChild(sl, "sliderInsetIcon");
            verify(icon !== null);
            compare(icon.visible, true);
            compare(icon.iconSize, 24);
            // At value 0, icon moves to inactive track and remains visible.
            st.value = 0;
            waitForRendering(sl);
            compare(icon.visible, true);

            // XS hides inset icon (M3 rule: no inset icon below 40 dp track).
            host.sz = M.SliderDefaults.XSmall;
            waitForRendering(sl);
            compare(icon.visible, false);

            // XL uses 96 dp track, 108 dp handle, 32 dp icon.
            host.sz = M.SliderDefaults.XLarge;
            waitForRendering(sl);
            compare(sl.implicitHeight, 108);
            compare(icon.visible, true);
            compare(icon.iconSize, 32);
        }
    }
}
